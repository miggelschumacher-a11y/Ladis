
{i.i.}
{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 01.07.1997
  Stand  : 11.04.2001
  Hauptprogramm, Hauptfunktionswahl. Hier beginnt und endet das Programm,
  von hier aus werden alle Unterfunktionen gestartet. Globale Variablen
  werden hier initialisiert, Vor- und Nacharbeiten zum Programm erledigt.}

//Historie:
//MD 28.07.2011 Auch das Proben-Hkz "s. Kunde" berücksichtigen
//MD 05.08.2011 Speicheranzeige mit FastMM4
//MD 20.09.2011 Lesen und Hinzufügen von Sätzen aus der Proben- und Prüfdatei
//MD 22.09.2011 Nachtragen einer Prüfberichtsnummer
//MD 27.09.2011 Konsistenzcheck der Proben- und Prüfdatei, Löschen Prüfdatensatz, Programmierer- Routinen ausblenden
//MD 05.10.2011 Neue Auswertung für GVO in eine CSV- Datei
//MD 15.11.2011 automatische AB
//MD 24.11.2011 Kundenauftragsnummer global merken
//MD 14.12.2011 Export der Analysearten modifiziert
//MD 05.01.2012 Export von Prüfberichten nach PA-Nummer
//MD 07.02.2012 Erweiterung des Kundenexports
//MD 16.03.2012 Automatische Größenveränderung in der "Prüfdatei"
//MD 07.05.2012 EXPORT- Funktionen nutzen
//MD 24.09.2012 "ISDNZugriff" wird nicht mehr benötigt und als Änderungsmerker benutzt
//MD 12.10.2012 Erweiterung der "Ergebnisse in Textform" von 40 auf 800 Zeichen
//MD 17.10.2012 Erweiterung der "variablen Parameter" von 40 auf 800 Zeichen
//MD 06.11.2012 Alternative Methode auf Prüfberichten
//MD 26.02.2013 Korrektur Erweiterung der "Ergebnisse in Textform" - erster Satz wurde falsch gespeichert
//MD 12.03.2013 Neue Programmiererfunktion "PA- Nummer nachtragen"
//MD 20.03.2013 Reorgnisieren mit Probencheck im Quiet- Modus
//MD 18.04.2013 Verdichten von Angebots-, Auftrags- und Proformapositionen; Fakturdaten richtig schreiben
//MD 07.05.2013 Barcodes nachdrucken
//MD 12.07.2013 Tagesstatistik der Proben und Prüfberichte
//MD 15.07.2013 Vergrößerung des "ProbenType" auf 5300 Bytes pro Datensatz
//MD 17.07.2013 PBsprache auf Defaultwert setzen
//MD 02.08.2013 Import E-Mailadressen für PB- Versand
//MD 03.09.2013 FTP-Export Probenstatus
//MD 12.09.2013 Felder FTPVerz initialisieren
//MD 21.10.2013 Nachdruck von Belegen
//MD 03.12.2013 Feld Land aus Kundenstamm entfallen
//MD 09.04.2014 Exportieren des VersenderLandKz'
//XF 17.12.2014 Importdateien Probenbegleitschein IN-AUS Labor
//XF 05.05.2015 Auslesen/Importieren PROBEN, nicht in c:\ sondern in c:\temp
//KAF 08.07.2015 Read the first line of the file «ladis-version-info.txt»
//XF 15.07.2015 Add a block «try...except...end» at FTP funktion.
//XF 28.09.2015 Export process, VersenderLandKz allways will have a value.
//XF 29.09.2015 Korrigiert auch für laufende Proben.
//XF 07.12.2015 Analysecode aus der Prüfdatei stimmen
//XF 20.04.2016 Neue Menu-Option, um FAKTTU-Daten zu stimmen
//MS 18.02.2019
// PDF_Batch_Herstellen und XML_PBEXPORT korrigiert.
// In beiden Fällen wird die Routine "DruckePruefBericht4" aufgerufen,
// bei der jetzt der Parameter für die Sprachen gesetzt ist.
// War vorher nil, was zu gelegentlichen Abstürzen führte.
// MS: 19.02.2019
// Beim Export wird bei Fehlern in den Routinen "ExportAuftragsdatei" und
// "ExportProformadatei" das Programm nicht mehr abgebrochen,
// sondern die fehlerhaften Datensätze werden in die Log-Datei geschrieben und
// das Programm läuft weiter.
// Außerdem wird jetzt in der Routine „ExportAuftragsdatei“ mit
// dem Jahr 2010 statt 2006 begonnen.
//MS 26.06.2020
// Neue Methoden ("MehrereDatensaetzeAuslesen" und "MehrereDatensaetzeEinfuegen")
// zum automatischen Auslesen und Einlesen verschwundener PI eingebaut.
// Neue Methode ("MehrerePB_NummerNachtragen")
// zum automatischen Korrigieren von PB-Nummern eingebaut.
// Beim Druck des Pruefauftrags wird automatisch eine Kopie an Docuware gesendet.




{$WARN UNIT_PLATFORM OFF}
{$WARN SYMBOL_PLATFORM OFF}
{ $define FullDebugMode On}
{ $define LogMemoryLeakDetailToFile}


unit Funktion;

interface

uses
  //FastMM4,  // deaktiviert
  Windows,
  {$SetPEFlags IMAGE_FILE_REMOVABLE_RUN_FROM_SWAP or IMAGE_FILE_NET_RUN_FROM_SWAP}
  Messages, SysUtils, Classes, Graphics, Controls, //MD 05.08.2011
  Forms, Dialogs, StdCtrls, ExtCtrls, Menus, ComCtrls, Buttons, Mask, FileCtrl,
  MPlayer, Printers, WinSpool, ComObj, ShlObj, ActiveX,    uLogUser,
  TypInfo,
  Mvz,
  DruFrage,
  Kunden1,
  Liefer1,
  Adress1,
  DefAn1,
  DefErg1,
  Probe1, Probe1a,
  Info1,
  PSystem,
  ReadMe,
  Subs,Calls,Sonstig,NetzIO,cscsv,DateUtils,WrkStop,IdBaseComponent,            //MD 03.09.2013
  IdComponent, IdTCPConnection, IdTCPClient, IdExplicitTLSClientServerBase,     //MD 03.09.2013
  IdFTP, IdFtpList, StrUtils, IdFTPCommon,                                      //MD 03.09.2013
  Nachdruck,                                                                    //MD 21.10.2013
  SyncObjs,
  Variants,
  uPDF,
  MVzS, Vcl.AppEvnts, uAuftragPosten, uHeristoKonfig, uEvalDB, uNevisDB,
  Excel_TLB,
  InfoText,
  uInfoTextManager,
  uBasisThreads,
  uPrognoseDB, uPbVersandOrdner, JvComponentBase, JvThreadTimer,
  uPbEmailVersand,
  uPbEmailVersandData,uProbe,Probe2,
  uPbVersandManager, uProbenBrow,
  uAutoAction, uAutoActionThreads, JvExStdCtrls, JvBehaviorLabel, JvExComCtrls, JvStatusBar,
  uPA_Threads,Vcl.Imaging.pngimage ,
  uProbeDelThread,
  uTcpClientManager,
  Typen;

type
  TOrdnerThreadDoneFn = procedure of object;
  TShowProbePrc = reference to procedure(aProbe : TProbe; aProbeEin: TProbeEin; aUlfd: integer);

  TMain = class(TForm)
    Menu: TMainMenu;
    Verwaltungen: TMenuItem;
    Dateimenue: TMenuItem;
    Hilfsprogramme: TMenuItem;
    Hilfe: TMenuItem;
    Info: TMenuItem;
    Beenden1: TMenuItem;
    HilfDiskverz: TMenuItem;
    HilfSystem: TMenuItem;
    HilfReorganisieren: TMenuItem;
    HilfInformation: TMenuItem;
    PrgInfoMenu: TMenuItem;
    LiesMich: TMenuItem;
    StatusZeile: TStatusBar;
    Programmtest1: TMenuItem;
    PrinterSetupDialog1: TPrinterSetupDialog;
    N1: TMenuItem;
    VerwKunden: TMenuItem;
    EndButton: TBitBtn;
    Label1: TLabel;
    N3: TMenuItem;
    UpdateVorbereiten: TMenuItem;
    HilfHandbuchEingabe: TMenuItem;
    OpenDialog: TOpenDialog;
    Auswertungen1: TMenuItem;
    VerknuepfungErstellen: TMenuItem;
    StatistikderProben1: TMenuItem;
    AllePrfberichteeinesKunden1: TMenuItem;
    AuswAnalysenListe: TMenuItem;
    DefAnalyseart: TMenuItem;
    Datenerfassung1: TMenuItem;
    Probeneingang: TMenuItem;
    AllgemeineInfosmerken1: TMenuItem;
    DefErgebnistext: TMenuItem;
    VerwLiefer: TMenuItem;
    VerwAdressen: TMenuItem;
    UpdateInternet: TMenuItem;
    ListederaktivenPCs1: TMenuItem;
    Datensicherung1: TMenuItem;
    AnalysenauswertungbermehrereJahre1: TMenuItem;
    AnzahlPBsundPAsermitteln1: TMenuItem;
    WelcherKundehateineAnalysegehabt1: TMenuItem;
    DoppeltePBNummernsuchen1: TMenuItem;
    ExcelAusgabevonWerteneinerAnalyse1: TMenuItem;
    AllePIseinerAnalysemitrotgelbgrn1: TMenuItem;
    DefinitionvonzustzlichenErgebnistexten1: TMenuItem;
    ExcelAusgabeListeeinerwhlbarenAnalyse1: TMenuItem;
    DatenexportAnalysearten1: TMenuItem;
    DatenexportKundendaten1: TMenuItem;
    MeldunganVeterinrdienst1: TMenuItem;
    DatenexportErgebnisse1: TMenuItem;
    DatenexportZusatztexte1: TMenuItem;
    DefinitionvonPaketen1: TMenuItem;
    N2: TMenuItem;
    AnwesenheitPruefleiter1: TMenuItem;
    ExcelAusgabeAnzahlproAnalysenartimZeitraum1: TMenuItem;
    ReorganisierenMitCheck: TMenuItem;
    DefinitionvonfestenParameterlisten1: TMenuItem;
    NeueDefinitionanlegen1: TMenuItem;
    DefinitionvonvariablenParameterlisten1: TMenuItem;
    NeueDefinitionanlegen2: TMenuItem;
    DefinitionvonWertelisten1: TMenuItem;
    NeueDefinitionanlegen3: TMenuItem;
    DefinitionvonMethoden1: TMenuItem;
    DefinitionvonStrukturen1: TMenuItem;
    SuchTest1: TMenuItem;
    Mitarbeiterverwaltung1: TMenuItem;
    DefinitionvonHilfslisten1: TMenuItem;
    Lagerraum1: TMenuItem;
    Vermittler1: TMenuItem;
    Laborbereiche2: TMenuItem;
    Pruefleiter: TMenuItem;
    Herkunftsland: TMenuItem;
    Verpackung1: TMenuItem;
    Sicherung1: TMenuItem;
    Transporteure: TMenuItem;
    NUangefordertper1: TMenuItem;
    FernsteuerungdiesesPCs1: TMenuItem;
    FernsteuerungBremen1: TMenuItem;
    FernsteuerungSuhling1: TMenuItem;
    AlternativeFernsteuerung1: TMenuItem;
    Datenexport1: TMenuItem;
    Sprachen1: TMenuItem;
    ImportvonKundendaten1: TMenuItem;
    Leerstelleneintragen1: TMenuItem;
    SprachenDebugFlag1: TMenuItem;
    ImportvonLieferdaten1: TMenuItem;
    ImportvonAdressdaten1: TMenuItem;
    ImportvonErgebnistexten1: TMenuItem;
    ImportvonzustzlErgebnistexten1: TMenuItem;
    ProgrammiererHilfsroutinen1: TMenuItem;
    InhaltderProbendatei1: TMenuItem;
    ImportvonPaketpreisen1: TMenuItem;
    InhaltSchlsselverzeichnis1: TMenuItem;
    PIInfosauslesen1: TMenuItem;
    Einzeldatensatzauslesen1: TMenuItem;            //MD 20.09.2011
    Einzeldatensatzeinfgen1: TMenuItem;             //MD 20.09.2011
    PBNummernachtragen1: TMenuItem;                 //MD 22.09.2011
    KonsistenzprfungderProbendatei1: TMenuItem;
    LscheneinesDatensatzesausderPrfdateiVorsicht1: TMenuItem; //MD 27.09.2011
    GVOAnalysenimZeitraum1: TMenuItem;
    ExcelAusgabeListeeinerwhlbarenAnalyse2: TMenuItem;
    Versanddatumsetzen1: TMenuItem;
    Versandliste1: TMenuItem;
    InfosfreinenKundenoffengeradefertig1: TMenuItem;                            //MD 05.10.2011
    E1: TMenuItem;
    ExcelausgabefrSchwermetalle1: TMenuItem;
    AllePrfberichteeinesKundendetailliert1: TMenuItem;
    K1: TMenuItem;
    LscheneinesDatensatzesausderPrfdateiVorsicht2: TMenuItem;                   //MD 05.01.2012
    PANummernnachtragen1: TMenuItem;                                            //MD 07.05.2013
    Barcodesnachdrucken1: TMenuItem;
    Arbeitsstationstoppen1: TMenuItem;
    BelegeinsArchivdrucken1: TMenuItem;                                         //MD 07.05.2013
    Pruefberichtegenehmingen1: TMenuItem;                                       //XF 16.06.2014
    ProbenBegleitscheininLabor1: TMenuItem;                                     //XF 16.06.2014
    PIInAusLabImport1: TMenuItem;
    ListederINAktivenPCs1: TMenuItem;                                           //XF 23.01.2015
    DeAktivierenKundenvonCSVDatei1: TMenuItem;                                  //XF 25.11.2014
    InhaltPCNet: TMenuItem;
    TimerHauptMenu: TTimer;
    lblLadisVersionInfo: TLabel;
    AnalysecodeausderPrfdateistimmen1: TMenuItem;
    APIProbenohneAuftragerfassen1: TMenuItem;                                   //XF 07.12.2015
    FaktuDatenBerichtigen: TMenuItem;                                           //XF 20.04.2016
    PINRFileExport1: TMenuItem;                                                 //XF 21.09.2016
    PBNummeraustauschen1: TMenuItem;
    N4: TMenuItem;
    N5: TMenuItem;
    N6: TMenuItem;
    PISatzauslesenmitanderePINr1: TMenuItem;
    mnLaborliste: TMenuItem;
    ApplicationEvents1: TApplicationEvents;
    Inhalt1: TMenuItem;
    HeristoKonfig: TMenuItem;
    mnParameterKunde: TMenuItem;
    EinenodermehrereDatenstzeauslesen1: TMenuItem;
    EinenodermehrereDatenstzeeinlesen1: TMenuItem;
    EineodermehrerePBNummernnachtragen1: TMenuItem;
    Prognose1: TMenuItem;
    DatenCheck1: TMenuItem;
    mnMesswertImportInfo: TMenuItem;
    estExcel1: TMenuItem;
    mnPreise: TMenuItem;
    tmPbVersandOrdner: TJvThreadTimer;
    StatusBar2: TStatusBar;
    EvalPerformanceInfo1: TMenuItem;
    mnPruefAuftragsliste: TMenuItem;
    Wirtschaftsprfer1: TMenuItem;
    est1: TMenuItem;
    FoodLimsImport1: TMenuItem;
    WirtschaftsprferCSVListe1: TMenuItem;
    mnDBAuswahl: TMenuItem;
    mnTestDB: TMenuItem;
    mnProduktionDB: TMenuItem;
    est2: TMenuItem;
    mnVorblaetter: TMenuItem;
    mnProbenabschluss: TMenuItem;
    ErzeugeXMLTestImportDaten1: TMenuItem;
    Prognose2: TMenuItem;
    StatusBar1: TJvStatusBar;
    Proben1: TMenuItem;
    est3: TMenuItem;
    MehrerePANummerndern1: TMenuItem;
    RGAnlagesimulieren1: TMenuItem;
    PIpruefen: TMenuItem;
    FaktuDaten1: TMenuItem;
    InitKundenXML1: TMenuItem;
    DBKundeninitialsieren1: TMenuItem;
    AbgrenzungoffenePB1: TMenuItem;
    Monate1: TMenuItem;
    PrognosePIListe2: TMenuItem;
    Zeitraum1: TMenuItem;
    ErstellefehlendeProbenausDBDaten1: TMenuItem;
    Prognosereparieren1: TMenuItem;
    WIP1: TMenuItem;
    WIP2: TMenuItem;
    Memorycheckonshutdown1: TMenuItem;
    DefinitionvonAVersionsTexten1: TMenuItem;
    DoppelteProbenstzesuchen1: TMenuItem;
    ReorgCheck1: TMenuItem;
    Lsch1: TMenuItem;
    MehrereDatenstzeausPruef1: TMenuItem;
    procedure Merke;
    procedure MerkeKeyDown(Sender: TObject; var Key: Word;
                           Shift: TShiftState);
    procedure Checkinput(Sender: TObject; Control:integer);
    procedure AktStat(st:string);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure DoShowHint(Sender: TObject);
    procedure Run;
    procedure PrgBeenden(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure PrgInfoMenuClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure HilfSystemClick(Sender: TObject);
    procedure Programmtest1Click(Sender: TObject);
    procedure HilfReorganisierenClick(Sender: TObject);
    procedure InfoClick(Sender: TObject);
    procedure HilfInformationClick(Sender: TObject);
    procedure LiesMichClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure HilfDiskverzClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure VerwKundenClick(Sender: TObject);
    procedure VerknuepfungErstellenClick(Sender: TObject);
    procedure Informationen1Click(Sender: TObject);
    procedure DefAnalyseartClick(Sender: TObject);
    procedure ProbeneingangClick(Sender: TObject);
    procedure AllgemeineInfosmerken1Click(Sender: TObject);
    procedure UpdateVorbereitenClick(Sender: TObject);
    procedure StatistikderProben1Click(Sender: TObject);
    procedure DefErgebnistextClick(Sender: TObject);
    procedure AuswAnalysenListeClick(Sender: TObject);
    procedure VerwLieferClick(Sender: TObject);
    procedure VerwAdressenClick(Sender: TObject);
    procedure UpdateInternetClick(Sender: TObject);
    procedure DefinitionvonPollenarten1Click(Sender: TObject);
    procedure DefinitionZusatztexteClick(Sender: TObject);
    procedure ListederaktivenPCs1Click(Sender: TObject);
    procedure Datensicherung1Click(Sender: TObject);
    procedure AnalysenauswertungbermehrereJahre1Click(Sender: TObject);
    procedure AnalysenauswertungbermehrereJahre2Click(Sender: TObject);
    procedure DefinitionLagerraum1Click(Sender: TObject);
    procedure AnzahlPBsundPAsermitteln1Click(Sender: TObject);
    procedure DefinitionvonSchwermetallen1Click(Sender: TObject);
    procedure WelcherKundehateineAnalysegehabt1Click(Sender: TObject);
    procedure DoppeltePBNummernsuchen1Click(Sender: TObject);
    procedure ExcelAusgabevonWerteneinerAnalyse1Click(Sender: TObject);
    procedure AllePrfberichteeinesKunden1Click(Sender: TObject);
    procedure AllePIseinerAnalysemitrotgelbgrn1Click(Sender: TObject);
    procedure DefinitionvonzustzlichenErgebnistexten1Click(Sender: TObject);
    procedure ExcelAusgabeListeeinerwhlbarenAnalyse1Click(Sender: TObject);
    procedure DatenexportAnalysearten1Click(Sender: TObject);
    procedure DatenexportKundendaten1Click(Sender: TObject);
    procedure MeldunganVeterinrdienst1Click(Sender: TObject);
    procedure DatenexportErgebnisse1Click(Sender: TObject);
    procedure DatenexportZusatztexte1Click(Sender: TObject);
    procedure DefinitionvonPaketen1Click(Sender: TObject);
    procedure AnwesenheitPruefleiter1Click(Sender: TObject);
    procedure AnzahlAktiverAnalysenClick(Sender: TObject);
    procedure DefinitionvonVitaminen1Click(Sender: TObject);
    procedure NeueDefinitionanlegen1Click(Sender: TObject);
    procedure ParameterFixEingabeClick(Sender: TObject);
    procedure NeueDefinitionanlegen2Click(Sender: TObject);
    procedure ParameterVarEingabeClick(Sender: TObject);
    procedure NeueDefinitionanlegen3Click(Sender: TObject);
    procedure ParameterWerEingabeClick(Sender: TObject);
    procedure DefinitionvonMethoden1Click(Sender: TObject);
    procedure DefinitionvonStrukturen1Click(Sender: TObject);
    procedure SuchTest1Click(Sender: TObject);
    procedure Mitarbeiterverwaltung1Click(Sender: TObject);
    procedure FernsteuerungClick(Sender: TObject);
    procedure Sprachen2Click(Sender: TObject);
    procedure Sprachen3Click(Sender: TObject);
    procedure ImportvonKundendaten1Click(Sender: TObject);
    procedure SprachenDebugFlag1Click(Sender: TObject);
    procedure ImportvonLieferdaten1Click(Sender: TObject);
    procedure ImportvonAdressdaten1Click(Sender: TObject);
    procedure ImportvonErgebnistexten1Click(Sender: TObject);
    procedure ImportvonzustzlErgebnistexten1Click(Sender: TObject);
    procedure InhaltderProbendatei1Click(Sender: TObject);
    procedure ImportvonPaketpreisen1Click(Sender: TObject);
    procedure InhaltSchlsselverzeichnis1Click(Sender: TObject);
    procedure PIInfosauslesen1Click(Sender: TObject);
    procedure PINRFileExport1Click(Sender: TObject);
    procedure Einzeldatensatzauslesen1Click(Sender: TObject);
    procedure Einzeldatensatzeinfgen1Click(Sender: TObject);
    //MS 12.06.2020
    procedure MehrereDatensaetzeAuslesen();
    //MS 12.06.2020
    procedure MehrereDatensaetzeEinfuegen();
    //MS 12.06.2020
    procedure MehrerePB_NummerNachtragen();
    procedure PBNummernachtragen1Click(Sender: TObject);
    procedure PBNummeraustauschen1Click(Sender: TObject);
    procedure KonsistenzprfungderProbendatei1Click(Sender: TObject);
    procedure LscheneinesDatensatzesausderPrfdateiVorsicht1Click(Sender: TObject);
    procedure GVOAnalysenimZeitraum1Click(Sender: TObject);
    procedure VersanddatunSetzen(Sender: TObject);
    procedure Versandliste1Click(Sender: TObject);
    procedure InfosfreinenKundenoffengeradefertig1Click(Sender: TObject);
    procedure E1Click(Sender: TObject);                                         //MD 05.01.2012
    procedure Testcsv(Sender: TObject);
    procedure ExcelausgabefrSchwermetalle1Click(Sender: TObject);
    procedure AllePrfberichteeinesKundendetailliert1Click(Sender: TObject);
    procedure K1Click(Sender: TObject);
    procedure AllesExportieren;
    procedure FTP_Hochladen;                                                    //MD 03.09.2013
    procedure LscheneinesDatensatzesausderPrfdateiVorsicht2Click(Sender: TObject);
    procedure PANummernnachtragen1Click(Sender: TObject);                       //MD 07.05.2013
    procedure Barcodesnachdrucken1Click(Sender: TObject);
    procedure Arbeitsstationstoppen1Click(Sender: TObject);                     //MD 07.05.2013
    procedure BelegeinsArchivdrucken1Click(Sender: TObject);                    //MD 21.10.2013
    procedure Pruefberichtegenehmingen1Click(Sender: TObject);                  //XF 16.06.2014
    procedure ProbenbegleitscheinInLabor1Click(Sender: TObject);                //XF 16.06.2014
    procedure PIInAusLabImport1Click(Sender:TObject);                           //XF 16.06.2014
    procedure DeAktivierenKundenvonCSVDatei1Click(Sender:TObject);              //XF 25.11.2014
    procedure ListederINAktivenPCs1Click(Sender:TObject);                       //XF 23.01.2015
    procedure InhaltPCNetClick(Sender: TObject);
    procedure TimerHauptMenuTimer(Sender: TObject);                             //XF 09.02.2015
    procedure AnalysecodeausderPrfdateistimmen1Click(Sender: TObject);
    procedure APIProbenohneAuftragerfassen1Click(Sender: TObject);
    Procedure TagPIs_NachDB;                                                    //XF 18.11.2019
    procedure XML_Herstellen;                                                   //XF 19.01.2016
    Procedure PDF_Batch_Herstellen;                                             //XF 12.05.2017
    procedure FaktuDatenBerichtigenClick(Sender: TObject);                      //XF 20.04.2016
    procedure PaNrFestEintragen(pPANr:integer; pPADatum:string; pKuNr:integer); //XF 20.04.2016
    procedure PISatzauslesenmitanderePINr1Click(Sender: TObject);               //XF 29.09.2016
    procedure CheckReorganisierung;
    procedure mnLaborlisteClick(Sender: TObject);
    procedure Inhalt1Click(Sender: TObject);
    procedure HeristoKonfigClick(Sender: TObject);
    procedure mnParameterKundeClick(Sender: TObject);
    procedure EinenodermehrereDatenstzeauslesen1Click(Sender: TObject);
    procedure EinenodermehrereDatenstzeeinlesen1Click(Sender: TObject);
    procedure EineodermehrerePBNummernnachtragen1Click(Sender: TObject);
    procedure mnImportVonGlobalClick(Sender: TObject);
    procedure DatenCheck1Click(Sender: TObject);
    procedure mnMesswertImportInfoClick(Sender: TObject);
    procedure mnExcelTestenClick(Sender: TObject);
    procedure mnPreiseClick(Sender: TObject);
    procedure mnWirkstoffVerwaltungClick(Sender: TObject);
    procedure tmPbVersandOrdnerTimer(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure EvalPerformanceInfo1Click(Sender: TObject);
    procedure mnPruefAuftragslisteClick(Sender: TObject);
    procedure Wirtschaftsprfer1Click(Sender: TObject);
    procedure est1Click(Sender: TObject);
    procedure FoodLimsImport1Click(Sender: TObject);
    procedure WirtschaftsprferCSVListe1Click(Sender: TObject);
    procedure mnTestDBClick(Sender: TObject);
    procedure mnProduktionDBClick(Sender: TObject);
    procedure est2Click(Sender: TObject);
    procedure mnVorblaetterClick(Sender: TObject);
    procedure mnProbenabschlussClick(Sender: TObject);
    procedure ErzeugeXMLTestImportDaten1Click(Sender: TObject);
    procedure Proben1Click(Sender: TObject);
    procedure MehrerePANummerndern1Click(Sender: TObject);
    procedure RGAnlagesimulieren1Click(Sender: TObject);
    procedure PApruefenClick(Sender: TObject);
    procedure PIpruefenClick(Sender: TObject);
    procedure FaktuDaten1Click(Sender: TObject);
    procedure InitKundenXML1Click(Sender: TObject);
    procedure DBKundeninitialsieren1Click(Sender: TObject);
    procedure AbgrenzungoffenePB1Click(Sender: TObject);
    procedure Monate1Click(Sender: TObject);
    procedure PrognosePIListe2Click(Sender: TObject);
    procedure Zeitraum1Click(Sender: TObject);
    procedure ErstellefehlendeProbenausDBDaten1Click(Sender: TObject);
    procedure Prognosereparieren1Click(Sender: TObject);
    procedure Memorycheckonshutdown1Click(Sender: TObject);
    procedure WIP2Click(Sender: TObject);
    procedure DefinitionvonAVersionsTexten1Click(Sender: TObject);
    procedure DoppelteProbenstzesuchen1Click(Sender: TObject);
    procedure ReorgCheck1Click(Sender: TObject);
    procedure MehrereDatenstzeausPruef1Click(Sender: TObject);
    procedure Lsch1Click(Sender: TObject);
  private
    { Private-Deklarationen }
    FprpConnectionString01 : string;
    FprpConnectionString02 : string;
    FprpDevMode : Boolean;
    fTagesstatistikInDB : Boolean;
    fHeristoKonfig: THeristoKonifg;
    fEvalDB: TEvalDB;
    // Thread
    fPbEmailVersand: TPbEmailVersand;
    // Thread
    fPbVersandOrdner : TPbVersandOrdner;
    fAutoActionThread: TAutoActionThread;
    fInfoTextListe : TInfoTextManager;
    fPbVersandManager: TPbVersandManager;
    fLogUserData: TLogUserData;
    fPA_Thread: TPA_Thread;
    fPA_DelThread: TPA_DelThread;
    fProbeDelThread : TProbeDelThread;
    class var
      fStaticGreenFlag: TPngImage;
    class var fStaticLaborLib: integer;
    procedure OnEvalDB_Info(var Msg : TMessage);message cOnEvalDB_Info;
    procedure setConnectionString(aInit: Boolean = true);
    procedure AppException(sender:TObject; E : Exception);
    procedure SpeicherException();
    procedure OnHeristoKonfigClosed(var Msg : TMessage);message cOnHeristoKonfigClosed;
    procedure OnEvalDB_Call(var Msg : TMessage);message cOnEvalDB_Call;
    procedure OnParaNichtGefunden(var Msg : TMessage);message cOnParaNichtGefunden;
    procedure OnExcelParaPruefen(var Msg : TMessage);message cOnExcelParaPruefen;
    procedure OnErrorFromEvalDB(var Msg : TMessage);message cOnErrorFromEvalDB;
    procedure OnShowAnalyse(var Msg : TMessage);message cOnShowAnalyse;
    procedure OnRefeshAnalyse(var Msg : TMessage);message cOnRefeshAnalyse;
    procedure OnRefeshPaket(var Msg : TMessage);message cOnRefeshPaket;
    procedure OnShowPaket(var Msg : TMessage);message cOnShowPaket;
    procedure OnShowFixPara (var Msg : TMessage);message cOnShowFixPara;
    procedure OnRefeshFixPara (var Msg : TMessage);message cOnRefeshFixPara;
    procedure OnProgressbar(var Msg : TMessage);message cOnProgressbar;
    procedure OnSyncOutOrdner (var Msg : TMessage);message cOnSyncOutOrdner;
    procedure OnAfterShow (var Msg : TMessage);message cOnAfterShow;
    procedure OnPbVersandInfo (var Msg : TMessage);message cOnPbVersandInfo;
    procedure OnWaitForThreadEnd(var Msg : TMessage);message cWaitForThreadEnd;
    procedure OnShowProbe (var Msg : TMessage);message cOnShowProbe;
    procedure ProbenAnalysePA (var Msg : TMessage);message cProbenAnalysePA;
    procedure DelProbenAnalysePA (var Msg : TMessage);message cDelProbenAnalysePA;
    procedure DelPI(var Msg : TMessage);message cDelPI;
    procedure OnPBfuerEineAnalyseDrucken(var Msg : TMessage);message cPBfuerEineAnalyseDrucken;

    procedure ShowProbe (const aPI: string;
                               aUlfd: integer;
                               aShowProbePrc: TShowProbePrc);
    procedure DruckePBS(aAutoAction: TAutoAction);
    procedure DoCloseLadis(var Msg : TMessage);message cOnCloseLadis;
    procedure OnShowKunde(var Msg : TMessage);message cOnShowKunde;
    procedure OnErrorAutoActionThread(var Msg : TMessage);message cOnErrorAutoActionThread;
    procedure OnAutoAction(var Msg : TMessage);message cOnAutoAction;
    function getCurrentConString:string;
    function CheckFreigabe:Boolean;
    function GetIP_Adress:string;
    procedure DoPbVersandEmailDoSend(aPbEmailVersandData : TPbEmailVersandData);
    procedure DoPbVersandEmailError(aPbEmailVersandData : TPbEmailVersandData);
    procedure SilentReorganisation;
  protected
    procedure WndProc(var msg : TMessage);override;
  public
    { Public-Deklarationen }
    FExcLog : TStringlist;
    VorzeitigerAbbruch : boolean;
    NeueProbe          : boolean;                                               //MD 15.11.2011
    gKundenauftrag     : astring;                                               //MD 24.11.2011
    EXP_Daten          : boolean;
    FTP_Daten          : boolean;                                               //MD 03.09.2013
    FTP_Transfer       : boolean;                                               //MS 06.03.2019
    INAUS_Dateien      : boolean;                                               //XF 17.12.2014
    XML_PBEXPORT       : boolean;                                               //XF 19.01.2016
    XML_PBEXPALL       : boolean;                                               //XF 19.01.2016
    XML_PDFBATCH       : boolean;                                               //XF 12.05.2017
    SENDTAGPINACHDB    : boolean;
    //ISDNServer : TIsdnServer;
    STOP_BEFEHL        : boolean;                                               //XF 08.05.2015
    EXPORT_SQLSRV      : boolean;                                               //XF 14.04.2016
    PAKET_INIT         : boolean;                                               //MS 11.08.2020
    IMPORT_GLIMS       : boolean;                                               //MS 18.08.2020
    FIXPARA_PREIS_KUNDE: boolean;                                               //MS 17.12.2020
    AUTO_ACTION        : boolean;                                               //MS 11.01.2020
    LAFAKTU_BUCHUNG    : boolean;                                               //MS 26.09.2022
    // MS 15.07.2021
    // Dieses Flag dient zum An- und Ab-schalten von Aktionen, die nur im Normalbetrieb gebraucht werden
    NORMAL_RUN         : boolean;
    CLEAN_RESULTS      : boolean;
    fLafaktuExport     : boolean;                                               //MS 08.03.2023
    fEvalPA            : boolean;                                               //MS 24.04.2023
    fCheck_PA_Gedruckt : boolean;                                               //MS 01.09.2025
    fRepair            : boolean;                                               //MS 01.06.2023
    fVisioImport       : boolean;                                               //MS 05.07.2023
    fOhneBefund        : boolean;                                               //MS 03.01.2024
    fPrognose          : boolean;                                               //MS 01.02.2024
    fWIP               : boolean;                                               //MS 01.04.2025
    fReorganisieren    : boolean;                                               //MS 27.05.2025
    procedure ThreadBeenden(aThread : TBasisThread);
    class procedure LogEvent(const aLog : string);
    function CheckUniqueUser:Boolean;
    procedure LogException(ExceptObj: TObject; ExceptAddr: Pointer; IsOS: Boolean);
    property CurrentConString : string read getCurrentConString;
    property prpConnectionString01 : string read FprpConnectionString01;
    property prpConnectionString02 : string read FprpConnectionString02;
    property prpDevMode : Boolean read FprpDevMode write FprpDevMode;
    property PbVersandOrdner : TPbVersandOrdner read fPbVersandOrdner write fPbVersandOrdner;
    property AutoActionThread: TAutoActionThread read fAutoActionThread write fAutoActionThread;
    property PbVersandManager: TPbVersandManager read fPbVersandManager;
    property IP_Adress: string read GetIP_Adress;
    property EvalDB: TEvalDB read fEvalDB write fEvalDB;
    class property StaticGreenFlag: TPngImage read fStaticGreenFlag write fStaticGreenFlag;
    class property StaticLaborLib: integer read fStaticLaborLib write fStaticLaborLib;
  end;

var
  Main: TMain;
  snr: integer;                                                                 //MD 07.05.2012
  gProgrammStartZeitpunkt : TDatetime;

implementation

uses
 Password, Druck1, Combo, TextEin, Film, AusFrage, Auswert,DefAn2,Paket2,
 ErgTxt1, Paket1, SelEin, StartTop, DefFp1, DefVp1, DefWp1, DefZu1, DefMet1,
 Strukt1, Leg1, LegFrage, Match, Handbuch, GridEinS, fUniLab01,ImpExp,
 ProbVor1 , uLarborArbeitsListeForm, uUniLabSql, IniFiles, JclDebug,
 JclHookExcept, uEMail, dFTP, dPerformanceInfo, uParaBrow, uCheckDateiParameter,
 uStringlistEx, JclStrings, CsvReader, uPrognose, JclFileUtils, JclAnsiStrings,
 uPerformanceInfo,uImportVonGlims, uGlimsAktion, uDatenCheck, uMesswertInfoForm, uExportToExcel, uPreisForm,
 DefFP2, uFixParaManager, uAnalysenManager, uPaketManager, uAutoActionManager,
// uPrintPDF,
 ShellApi, uWirkstoffForm,   System.IOUtils, uMitarbeiterOrdner, uKonfig, uPbVersandForm, uException, uLafaktuManager,
  Probe4, JclSysInfo, uPbVersand, uPruefsatz, Math, uLafaktuExportForm,
  uPruefBrow, Kunden2, uGlimsImportForm, uMailManager, uAutoActionDB, uProbeManager, uLadisProgressForm, uVorblattManager,
  dDB, uMethodenManager, uVisioManager, uXmlImport, uLaborManager, uPA_Info, uKundeManager, dParameter,
  uProbenAnalysePA, uWorkInProgress, uLkJSON, uPrognosePI_List, dProbe, uDatumForm, uStruktur, dStruktur, uWIP_CSVgegenDB, uProbenAnalyse,
  uMessageReceiver, uA_VersionTextForm, uDoppelteForm, uListForm, JvListBox;
//  dDB, uMethodenManager, uVisioManager, uXmlImport, uLaborManager, uPA_Info, uKundeManager, dParameter,  uMessageReceiver,
//  uProbenAnalysePA, uWorkInProgress, uLkJSON, uPrognosePI_List, dProbe, uDatumForm, uStruktur, dStruktur, uWIP_CSVgegenDB, uProbenAnalyse;



{$R *.DFM}

//******* Hier beginnen die Methoden dieses Formulars *************************

function TMain.getCurrentConString:string;
begin
  if prpDevMode
  then result := prpConnectionString02
  else result := prpConnectionString01;
end;

procedure TMain.AppException(sender:TObject; E : Sysutils.Exception);
const cSection = 'Exception-Email-Adressen';
var
  mIni : TIniFile;
  mMail,
  mAdressen: TStringlist;
  s,mFilePath : string;
  i : integer;
  mTmpOleEx : EOleException;
begin
  if E is EStill then
    exit;

  mTmpOleEx := nil;
  s := E.Message;
  // Keine VCL-Exceptions dem Anwender zeigen.
  if E is EOleException then
  begin
    mTmpOleEx := E as EOleException;
//    s := s + #13#10 + mTmpOleEx.Source;
//    if Pos('Ungültige Autorisierungsangabe',E.Message) > -1 then
//    begin
//    s := s + #13#10 + 'Vermutlich kann keine Verbindung zur Datenbank hergestellt werden.' +
//             #13#10 + 'Bitte prüfen Sie in der Ladis.ini die entprechenden Einträge.' +
//             #13#10 + 'Evt. ist sie defekt und kann nicht mehr verwendet werden!';
//    end;
  end;

  if (Pos('Module "Vcl.ComCtrls"',s) < 1)
  and (Pos('Module "Vcl.Grids"',s) < 1)
  and (Pos('Module "Vcl.Forms"',s) < 1)
  then LadisMessage(s);

  try
    mFilePath := ExtractFilePath(ParamStr(0)) + 'Ladis.ini';
    if(FileExists(mFilePath))then
    begin
      mIni := TIniFile.Create(mFilePath);
      mMail := TStringlist.Create;
      mAdressen := TStringlist.Create;
      try
        // In der INI ist festgelegt, ob in Exception-Log-Datei geschrieben wird.
        if mIni.ReadBool('Exception-Log','Aktiv', false)then
          SpeicherException();

        // In der INI sind die Email-Adressen derjenigen hinterlegt,
        // die über die Exception benachrichtigt werden sollen.
        mIni.ReadSection(cSection,mAdressen);
        // Sind überhaupt Adresen hinterlegt?
        if(mAdressen.Count > 0)then
        begin
          // Es sind Adressen hinterlegt.
          for i := 0 to mAdressen.Count-1 do
          begin
            s := Trim(mIni.ReadString(cSection,mAdressen[i], ''));
            if(s <> '')then
            begin
              if i = 0 then
                mMail.Values['to'] := s
              else
                mMail.Values[Format('to%.2d',[i])] := s;
            end;
          end;

          if(mMail.Count > 0)then
          begin
            mMail.Values['subject'] := 'Ladis-Exception';
            s := '';
            for i := 0 to FExcLog.Count-1 do
            begin
              s := s + FExcLog[i] + '<br>';
            end;
            mMail.Values['body'] := s + '<br>';

            TEmail.EmailSMTP(mMail);
          end;
        end;
      finally
        mAdressen.Free;
        mMail.Free;
        mIni.Free;
      end;
    end;
  except
    on E : Exception do
      LadisMessage(E.Message);
  end;

  if E is EOleException then
  begin
    mTmpOleEx := E as EOleException;
    if Pos('Ungültige Autorisierungsangabe',E.Message) > -1 then
      Application.Terminate;
  end;
end;


procedure TMain.SpeicherException();
var
  mExcLogFilePath : string;
  mExcLogHistorie : TStringlist;
begin
  mExcLogHistorie := TStringlist.Create;
  try
      mExcLogFilePath := ExtractFilePath(ParamStr(0)) + 'LadisExceptionLog.log';
      if FileExists(mExcLogFilePath)then
        mExcLogHistorie.LoadFromFile(mExcLogFilePath);
      mExcLogHistorie.Insert(0,DateTimeToStr(now));
      mExcLogHistorie.Insert(1,'Computername: ' + SysInfo.ComputerName);
      mExcLogHistorie.Insert(2,'PC-Nr: ' + IntToStr(pcnr));
      mExcLogHistorie.Insert(3,'Anwender: ' + Trim(Trim(Zugriff.Vorname) + ' ' + Trim(Zugriff.Nachname)));
      mExcLogHistorie.Insert(4,'Personalnummer: ' + IntToStr(Zugriff.Nummer));
      mExcLogHistorie.Insert(5,FExcLog.Text);
      mExcLogHistorie.Add('');
      mExcLogHistorie.SaveToFile(mExcLogFilePath);
  finally
    mExcLogHistorie.Free;
  end;
end;

procedure TMain.OnHeristoKonfigClosed(var Msg : TMessage);
begin
  fHeristoKonfig := nil;
end;

procedure TMain.OnEvalDB_Call(var Msg : TMessage);
var
  mEvalData : TEvalData;
begin
  // Wenn Ladis mit dem Parameter "/OHNE_BEFUND" order "/PROGNOSE" gestartet wurde,
  // läuft es in einem Server-Task, in dem die Procedure "DoOhneBefund" aus Probe4.pas
  // oder "StaticDoPrognoseAktuellerMonat" aus Funktion.pas aufgerufen wird.
  // Der Thread "fEvalDB" ist dort nicht initialisert.
  if ( fOhneBefund or fPrognose)
  and not Assigned(fEvalDB)
  then exit;

  // Die Daten kommen aus verschiedenen Units.
  mEvalData := TEvalData(Pointer(Msg.WParam));
  if InSendMessage
  then ReplyMessage(1);

  fEvalDB.SyncDB(mEvalData);
end;

procedure TMain.OnParaNichtGefunden(var Msg : TMessage);
var
  mInfo: TStringlist;
  mCheckDateiParameter : TCheckDateiParameter;
begin
  mCheckDateiParameter := TCheckDateiParameter.Create();

  mInfo := TStringList.Create;
  try
    mInfo.AddStrings(TStringList(Pointer(Msg.WParam)));
    if InSendMessage then
      ReplyMessage(1);

    try
      // aMsg.LParam -> KundeNr
      mCheckDateiParameter.EmailAnSachbearbeiter(mInfo, Msg.LParam );
      mInfo.Insert(0,'Der Kunde benötigt eine Übersetzung der Ladis-Parameter.');
      mInfo.Insert(1,'Bitte ergänzen Sie die fehlenden Werte gemäß der folgenden Hinweise!');
      mInfo.Insert(2,'');
      LadisMessage(mInfo.Text);
    except
      on E : EKeineEmailAdresseVorhanden do
        LadisMessage(E.Message);
    end;
  finally
    mInfo.Free;
    mCheckDateiParameter.Free;
  end;
end;

procedure TMain.OnExcelParaPruefen(var Msg: TMessage);
var
  mDateiParameter : TCheckDateiParameter;
begin
  try
    mDateiParameter := TCheckDateiParameter(Pointer(Msg.WParam));
    mDateiParameter.Pruefen(mDateiParameter.Liste);
  finally
    if InSendMessage then
      ReplyMessage(1);
  end;
end;

procedure TMain.OnErrorFromEvalDB(var Msg : TMessage);
var
  s : string;
begin
  s := PChar(Msg.WParam);

  if InSendMessage then
    ReplyMessage(1);

  LadisMessage(s);
end;

procedure TMain.OnShowAnalyse(var Msg : TMessage);
var
  mAnalyseDef: TAnalyseDef;
  i : integer;
begin
  if CheckZugriffT(11) = false then
  begin
    LadisMessage('Sie habe nicht die Berechtigung (11) zum Öffnen der Analyse!');
    exit;
  end;

  for I := 0 to Screen.FormCount-1 do
  begin
    if (Screen.Forms[i] is TAnalyseDef) then
    begin
      mAnalyseDef := TAnalyseDef(Screen.Forms[i]);
      if (mAnalyseDef.Data.Nummer = Msg.WParam) then
      begin
        Screen.Forms[i].BringToFront;
        Screen.Forms[i].WindowState := TWindowState.wsNormal;
        exit;
      end;
    end;
  end;

  Application.CreateForm(TAnalyseDef,mAnalyseDef);
  mAnalyseDef.Run(Msg.WParam,false);
end;

procedure TMain.OnRefeshAnalyse(var Msg : TMessage);
var
  mAnalyseDef: TAnalyseDef;
  i : integer;
begin
  for I := 0 to Screen.FormCount-1 do
  begin
    if (Screen.Forms[i] is TAnalyseDef) then
    begin
      mAnalyseDef := TAnalyseDef(Screen.Forms[i]);
      if (mAnalyseDef.Data.Nummer = Msg.WParam) then
      begin
        mAnalyseDef.Run(Msg.WParam, false);
        exit;
      end;
    end;
  end;
end;

procedure TMain.OnRefeshPaket(var Msg : TMessage);
var
  mPaketStamm : TPaketStamm;
  i : integer;
begin
  for I := 0 to Screen.FormCount-1 do
  begin
    if (Screen.Forms[i] is TPaketStamm) then
    begin
      mPaketStamm := TPaketStamm(Screen.Forms[i]);
      if (mPaketStamm.Data.Nummer = Msg.WParam) then
      begin
        mPaketStamm.Run(Msg.WParam);
        exit;
      end;
    end;
  end;
end;

procedure TMain.OnShowPaket(var Msg : TMessage);
var
  mPaketStamm : TPaketStamm;
  i : integer;
begin
//  if CheckZugriffT(11) = false then
//  begin
//    LadisMessage('Sie habe nicht die Berechtigung (11) zum Öffnen der Analyse!');
//    exit;
//  end;

  for I := 0 to Screen.FormCount-1 do
  begin
    if (Screen.Forms[i] is TPaketStamm) then
    begin
      mPaketStamm := TPaketStamm(Screen.Forms[i]);
      if (mPaketStamm.Data.Nummer = Msg.WParam) then
      begin
        Screen.Forms[i].BringToFront;
        Screen.Forms[i].WindowState := TWindowState.wsNormal;
        exit;
      end;
    end;
  end;

  Application.CreateForm(TPaketStamm,mPaketStamm);
  mPaketStamm.Run(Msg.WParam);
end;

procedure TMain.OnShowFixPara (var Msg : TMessage);
var
  i : integer;
  mParaFixEingabe : TParaFixEingabe;
begin
  if CheckZugriffT(55) = false then begin
    LadisMessage('Ihnen fehlt die Berechtigung (55) zum Öffnen der Fest-Parameter!');
    exit;
  end;

  for I := 0 to Screen.FormCount-1 do
  begin
    if (Screen.Forms[i] is TParaFixEingabe) then
    begin
      mParaFixEingabe := TParaFixEingabe(Screen.Forms[i]);
      if (mParaFixEingabe.ListNr = Msg.WParam)
      and (mParaFixEingabe.Data.Nummer = Msg.LParam)then
      begin
        Screen.Forms[i].BringToFront;
        Screen.Forms[i].WindowState := TWindowState.wsNormal;
        exit;
      end;
    end;
  end;

  Application.CreateForm(TParaFixEingabe,mParaFixEingabe);
  mParaFixEingabe.Run(Msg.WParam,Msg.LParam);
end;

procedure TMain.OnRefeshFixPara (var Msg : TMessage);
var
  i : integer;
  mParaFixEingabe : TParaFixEingabe;
begin
  for I := 0 to Screen.FormCount-1 do
  begin
    if (Screen.Forms[i] is TParaFixEingabe) then
    begin
      mParaFixEingabe := TParaFixEingabe(Screen.Forms[i]);
      if (mParaFixEingabe.ListNr = Msg.WParam)
      and (mParaFixEingabe.Data.Nummer = Msg.LParam)then
      begin
        mParaFixEingabe.Run(Msg.WParam,Msg.LParam);
        exit;
      end;
    end;
  end;
end;

procedure TMain.OnProgressbar(var Msg : TMessage);
var
  mProgressbarHelper: TProgressbarHelper;
  mInfoText : TInfoText;
begin
  mProgressbarHelper := TProgressbarHelper(Pointer(Msg.LParam));
  case TProgressbarAction(Msg.WParam) of
    pbaStart: begin
      mInfoText := TInfoText.Create(mProgressbarHelper.InfoTextID,mProgressbarHelper.AbbruchFn);
      mInfoText.SetText(mProgressbarHelper.Info);
      mInfoText.SetMax(mProgressbarHelper.Max, mProgressbarHelper.UntenText);
      mInfoText.Show();
      fInfoTextListe.Add(mInfoText);
    end; //pbaStart

    pbaProgress: begin
      if mProgressbarHelper.NeuMax
      then fInfoTextListe.SetMax(mProgressbarHelper.InfoTextID, mProgressbarHelper.Max,mProgressbarHelper.UntenText)
      else fInfoTextListe.SetTextUnten(mProgressbarHelper.InfoTextID,mProgressbarHelper.UntenText);

      fInfoTextListe.SetText(mProgressbarHelper.InfoTextID,mProgressbarHelper.Info);
      if mProgressbarHelper.CountUp
      then fInfoTextListe.Up(mProgressbarHelper.InfoTextID, mProgressbarHelper.StepCount);
    end; //pbaProgress

    pbaEnd: begin
      fInfoTextListe.Delete(mProgressbarHelper.InfoTextID);
    end; //pbaEnd
  end;

  if InSendMessage then
    ReplyMessage(1);
end;

procedure TMain.OnSyncOutOrdner (var Msg : TMessage);
begin
  if not Assigned(PbVersandOrdner)
  then exit;

  if (WaitForSingleObject(fPbVersandManager.DurchsuchenLaeuftEvent, 0) = WAIT_OBJECT_0)
    // Keine Ordner durchsuchen, wenn das Versand-Formular geoeffnet ist.
  and not TPbVersandForm.StaticInstanceIsActive
  then PbVersandOrdner.ContinueWork;

  if InSendMessage
  then ReplyMessage(1);
end;

procedure TMain.OnAfterShow (var Msg : TMessage);
begin
  if Assigned(fAutoActionThread)
  then fAutoActionThread.ContinueWork;
end;

procedure TMain.OnPbVersandInfo (var Msg : TMessage);
var
  s: PChar;
begin
  if not Assigned(fPbVersandOrdner)
  then exit;

  s := PChar(Msg.WParam);
  if S <> nil then
  begin
    // Durchsuchen fertig?
    try
      if(Msg.LParam = 1)
      then Statusbar1.SimpleText := s
      else Statusbar1.SimpleText := 'Durchsuche OUT-Ordner - ' + s;
    finally
      StrDispose(S);
    end;
  end;

  if InSendMessage
  then ReplyMessage(1);
end;

procedure TMain.OnWaitForThreadEnd(var Msg : TMessage);
begin
  Statusbar1.SimpleText := PChar(Msg.WParam);

  if InSendMessage
  then ReplyMessage(1);
end;


procedure TMain.OnShowKunde(var Msg : TMessage);
var
  I: Integer;
begin
  if CheckZugriffT(21)=false then exit;

  for I := 0 to Screen.FormCount-1
  do begin
    if(Screen.Forms[i] is TKundenStamm)
    and(TKundenStamm(Screen.Forms[i]).Data.Nummer = Msg.WParam)
    then begin
      Screen.Forms[i].BringToFront;
      exit;
    end; //if
  end;//for

  TKundenStamm.Create(Application).Run(Msg.WParam);
end;

procedure TMain.OnErrorAutoActionThread(var Msg : TMessage);
var
  s : string;
begin
  s := PChar(Msg.WParam);

  if InSendMessage
  then ReplyMessage(1);

  LadisMessage(s);
end;

procedure TMain.DruckePBS(aAutoAction: TAutoAction);
begin
  ShowProbe(IntToStr(aAutoAction.PI),
            aAutoAction.ULfd,
            // TShowProbePrc
            procedure(aProbe: TProbe; // Wird hier nicht gebraucht
                      aProbeEin : TProbeEin;
                      aUlfd: Integer // // Wird hier nicht gebraucht
                      )
            begin
              aProbeEin.AlleProbenbegleitscheineeinesPA1Click(nil);
              TAutoActionDB.StaticSetStatus(aAutoAction.ID, TAutoActionStatus.aasDone)
            end // <<< TShowProbePrc
             );
end;


procedure TMain.OnAutoAction(var Msg : TMessage);
var
  mAutoAction: TAutoAction;
begin
  if InSendMessage
  then ReplyMessage(1);

  mAutoAction := TAutoAction(Pointer(Msg.WParam)).Copy;
  try
    case mAutoAction.Kategorie of
      TAutoActionKategorie.aatPrintPBS: DruckePBS(mAutoAction);
    end; //case
  finally
    mAutoAction.Free;
  end;
end;

procedure TMain.ShowProbe (const aPI: string;
                                 aUlfd: integer;
                                 aShowProbePrc: TShowProbePrc);
var
  mProbeEin : TProbeEin;
  mProbe : TProbe;
  I: Integer;
begin
  mProbeEin := nil;
  mProbe := TProbe.Create;
  try
    if not mProbe.LoadProbe(aPI,false)
    then begin
      LadisMessage(Format('Konnte PI "%s" nicht finden!',[aPI]));
      exit;
    end;

    for I := 0 to Screen.FormCount-1
    do begin
      if(Screen.Forms[i] is TProbeEin)
      and(TProbeEin(Screen.Forms[i]).prpPI_Nr = mProbe.GetPI)
      then begin
        mProbeEin := TProbeEin(Screen.Forms[i]);
        Screen.Forms[i].BringToFront;
      end; //if
    end;//for

    if not Assigned(mProbeEin)
    then begin
      Application.CreateForm(TProbeEin,mProbeEin);
      mProbeEin.prpAuftragOhnePi := nil;
      mProbeEin.prpMsgWin := Handle;
      mProbeEin.Visible := false;
      mProbeEin.ParentHandle:= Handle;
      mProbeEin.Run(mProbe.LadisProbe.KundenNummer0,
                    mProbe.LadisProbe.PIDat,
                    mProbe.LadisProbe.PILfd,
                    mProbe.MonatJahr,
                    false // aProbenBegleitscheinScanned1
                    );
    end;//if

    aShowProbePrc(mProbe,mProbeEin,aUlfd);
//
//    if (Msg.LParam > 0)
//    and (Msg.LParam <= MaxPruefAuftrag)
//    then begin
//      for I := 0 to Screen.FormCount-1
//      do begin
//        if(Screen.Forms[i] is TPruefEinzel)
//        and(TPruefEinzel(Screen.Forms[i]).prpPI_Nr = mProbe.GetPI)
//        and(TPruefEinzel(Screen.Forms[i]).Ulfd = Msg.LParam)
//        then begin
//          Screen.Forms[i].BringToFront;
//          exit;
//        end; //if
//      end;//for
//
//      mProbeEin.ErgebnisGrid.Row := Msg.LParam;
//      mProbeEin.ErgebnisEingabeButton.Click;
//    end;//if
  finally
    mProbe.Free;
  end;
end;

procedure TMain.OnShowProbe (var Msg : TMessage);
begin
  if CheckZugriffT(61)=false
  then exit;

  ShowProbe (IntToStr(Msg.WParam),
             Msg.LParam,
             // TShowProbePrc
             procedure(aProbe: TProbe; aProbeEin : TProbeEin; aUlfd: Integer)
             var
               i : integer;
             begin
               if (aUlfd > 0)
               and (aUlfd <= MaxPruefAuftrag)
               then begin
                 for I := 0 to Screen.FormCount-1
                 do begin
                   if(Screen.Forms[i] is TPruefEinzel)
                   and(TPruefEinzel(Screen.Forms[i]).prpPI_Nr = aProbe.GetPI)
                   and(TPruefEinzel(Screen.Forms[i]).Ulfd = aUlfd)
                   then begin
                     Screen.Forms[i].BringToFront;
                     exit;
                   end; //if
                 end;//for

                 aProbeEin.ErgebnisGrid.Row := aUlfd;
                 aProbeEin.ErgebnisEingabeButton.Click;
               end;//if
             end // <<< TShowProbePrc
             );
end;

procedure TMain.ProbenAnalysePA (var Msg : TMessage);
var
  mProbenAnalysePA_ThreadData: TProbenAnalysePA_ThreadData;
begin
  mProbenAnalysePA_ThreadData:= TProbenAnalysePA_ThreadData(Msg.WParam);
  fPA_Thread.Lock.Acquire;
  try
    fPA_Thread.AddData(mProbenAnalysePA_ThreadData);
  finally
    fPA_Thread.Lock.Release;
    mProbenAnalysePA_ThreadData.Free;
  end;
end;

procedure TMain.DelProbenAnalysePA (var Msg : TMessage);
var
  mProbenAnalysePA_ThreadData: TProbenAnalysePA_ThreadData;
begin
  mProbenAnalysePA_ThreadData:= TProbenAnalysePA_ThreadData(Msg.WParam);
  fPA_DelThread.Lock.Acquire;
  try
    fPA_DelThread.AddData(mProbenAnalysePA_ThreadData);
  finally
    fPA_DelThread.Lock.Release;
    mProbenAnalysePA_ThreadData.Free;
  end;
end;

procedure TMain.DelPI(var Msg : TMessage);
var
  mProbenListe: TProbenListe;
begin
  mProbenListe:= TProbenListe(Msg.WParam);
  TProbeDelThread.StaticListLock.Acquire;
  try
    fProbeDelThread.AddProbe(mProbenListe);
  finally
    TProbeDelThread.StaticListLock.Release;
    mProbenListe.Free;
  end;
end;


procedure TMain.OnPBfuerEineAnalyseDrucken(var Msg : TMessage);
begin
  if CheckZugriffT(61)=false
  then exit;

  ShowProbe (IntToStr(Msg.WParam),
             Msg.LParam,
             // TShowProbePrc
             procedure(aProbe: TProbe; aProbeEin : TProbeEin; aUlfd: Integer)
             var
               i : integer;
             begin
               if (aUlfd > 0)
               and (aUlfd <= MaxPruefAuftrag)
               then begin
                 aProbeEin.ErgebnisGrid.Row := aUlfd;
                 aProbeEin.PbDruckButtonClick(aProbeEin.PbPdfDruckButton);
               end;//if
             end // <<< TShowProbePrc
             );
end;


procedure TMain.DoCloseLadis(var Msg : TMessage);
begin
  Close;
end;

function TMain.CheckUniqueUser:Boolean;
var
  mAktivePCs : TStringlist;
begin
  result := true;
  mAktivePCs := TStringlist.Create;
  try
    GetAktivePCliste(mAktivePCs);
    if (mAktivePCs.Count > 1) then
    begin
      LadisMessage('Es dürfen nur Sie als einziger Benutzer angemeldet sein!');
      ListeDerAktivenPCs1Click(nil);
      result := false;
    end;
  finally
    mAktivePCs.Free;
  end;
end;

function TMain.CheckFreigabe:Boolean;
begin
  result := true;
  if not prpDevMode then
  begin
    result := false;
    LadisMessage('Dieser Menüpunkt ist noch in Arbeit!');
  end;
end;

function TMain.GetIP_Adress:string;
begin
  result := Calls.GetLocalIP;
end;

procedure TMain.DoPbVersandEmailDoSend(aPbEmailVersandData : TPbEmailVersandData);
begin
  fPbEmailVersand.AddVersandData(aPbEmailVersandData);
end;

procedure TMain.DoPbVersandEmailError(aPbEmailVersandData : TPbEmailVersandData);
var
  s : string;
begin
  s := aPbEmailVersandData.MessageText;

  if InSendMessage
  then ReplyMessage(1);

  LadisMessage(s);
end;


procedure TMain.WndProc(var msg : TMessage);
begin
  case msg.Msg of
    cOnPbVersandEmailDoSend: DoPbVersandEmailDoSend(TPbEmailVersandData(msg.WParam));
    cOnPbVersandEmailDontWrite,
    cOnPbVersandEmailError: DoPbVersandEmailError(TPbEmailVersandData(msg.WParam));
  end; //case

  inherited WndProc(msg);

  if InSendMessage
  then ReplyMessage(1);
end;

class procedure TMain.LogEvent(const aLog : string);
var
  mExcLogFilePath : string;
  mExcLogHistorie : TStringlist;
begin
exit;
  mExcLogHistorie := TStringlist.Create;
  try
      mExcLogFilePath := ExtractFilePath(ParamStr(0)) + 'TraceLog.log';
      if FileExists(mExcLogFilePath)then
        mExcLogHistorie.LoadFromFile(mExcLogFilePath);
      mExcLogHistorie.Insert(0,DateTimeToStr(now));
      mExcLogHistorie.Insert(1,aLog);
      mExcLogHistorie.SaveToFile(mExcLogFilePath);
  finally
    mExcLogHistorie.Free;
  end;
end;



procedure TMain.LogException(ExceptObj: TObject; ExceptAddr: Pointer; IsOS: Boolean);
var
  s,TmpS: string;
  ModInfo: TJclLocationInfo;
  I: Integer;
  ExceptionHandled: Boolean;
  HandlerLocation: Pointer;
  ExceptFrame: TJclExceptFrame;
  mEOleEx : EOleException;
begin
  mEOleEx := nil;
  FExcLog.Clear;
  TmpS := ExceptObj.ClassName;
  if ExceptObj is Exception then
    TmpS := TmpS + ': ' + Exception(ExceptObj).Message;

  if ExceptObj is EOleException then
  begin
    mEOleEx := ExceptObj as EOleException;
    s := mEOleEx.Source;
//    if Pos('Ungültige Autorisierungsangabe',mEOleEx.Message) > -1 then
//    begin
//      s := s +
//              #13#10 + 'Vermutlich kann keine Verbindung zur Datenbank hergestellt werden.' +
//              #13#10 + 'Bitte prüfen Sie in der Ladis.ini die entprechenden Einträge.' +
//              #13#10 + 'Evt. ist sie defekt und kann nicht mehr verwendet werden!';
//    end;
    mEOleEx.Message := mEOleEx.Message + #13#10 + s;
    TmpS := TmpS + #13#10 + s;
  end;

  if IsOS then
    TmpS := TmpS + ' (OS Exception)';
  FExcLog.Add(TmpS);
  ModInfo := GetLocationInfo(ExceptAddr);
  FExcLog.Add(Format(
    '  Exception occured at $%p (Module "%s", Procedure "%s", Unit "%s", Line %d)',
    [ModInfo.Address,
     ModInfo.UnitName,
     ModInfo.ProcedureName,
     ModInfo.SourceName,
     ModInfo.LineNumber]));
  if stExceptFrame in JclStackTrackingOptions then
  begin
    FExcLog.Add('  Except frame-dump:');
    I := 0;
    ExceptionHandled := False;
    while not ExceptionHandled and
      (I < JclLastExceptFrameList.Count) do
    begin
      ExceptFrame := JclLastExceptFrameList.Items[I];
      ExceptionHandled := ExceptFrame.HandlerInfo(ExceptObj, HandlerLocation);
      if (ExceptFrame.FrameKind = efkFinally) or
          (ExceptFrame.FrameKind = efkUnknown) or
          not ExceptionHandled then
        HandlerLocation := ExceptFrame.CodeLocation;
      ModInfo := GetLocationInfo(HandlerLocation);
      s := GetEnumName(TypeInfo(TExceptFrameKind), Ord(ExceptFrame.FrameKind));
//      TmpS := Format('    Frame at $%p (type: %s',[ExceptFrame,s]);
      TmpS := Format('    (type: %s',[s]);
      if ExceptionHandled then
        TmpS := TmpS + ', handles exception)'
      else
        TmpS := TmpS + ')';
      FExcLog.Add(TmpS);
      if ExceptionHandled then
        FExcLog.Add(Format(
          '      Handler at $%p',
          [HandlerLocation]))
      else
        FExcLog.Add(Format(
          '      Code at $%p',
          [HandlerLocation]));
      FExcLog.Add(Format(
        '      Module "%s", Procedure "%s", Unit "%s", Line %d',
        [ModInfo.UnitName,
         ModInfo.ProcedureName,
         ModInfo.SourceName,
         ModInfo.LineNumber]));
      Inc(I);
    end;
  end;

  if Assigned(mEOleEx)then
  begin
    FExcLog.Add('Stacktrace');
    FExcLog.Add(mEOleEx.StackTrace);
  end;
end;

procedure TMain.Merke;
begin
  WFix.MainKoord.X:=Left;
  WFix.MainKoord.Y:=Top;
  SaveWFix;
end;

procedure TMain.setConnectionString(aInit: Boolean = true);
var
  mFilePath : string;
  mIniFile : TIniFile;
  //
  mServer,mDB,mCurrEnvironment : string;
  tmpIniKey : string;
  mOrgHandlerSelecTestDB: TNotifyEvent;
  mOrgHandlerSelecProduktionDB: TNotifyEvent;
  mStartEvalDB: Boolean;
  mStartPrognose: Boolean;
  mStartVersandOrdner: Boolean;
  mStartAutoActionThread : Boolean;
  mStartPA_Thread: Boolean;
  mStartPA_DelThread: Boolean;
  mStartProbeDelThread: Boolean;
  mEntwicklungsIni: Boolean;
  I: Integer;
begin
  mServer := '';
  mEntwicklungsIni := false;
  mStartEvalDB:= false;
  mStartPrognose:= false;
  mStartVersandOrdner:= false;
  mStartAutoActionThread := false;
  mStartPA_Thread := false;
  mStartPA_DelThread := false;
  mStartProbeDelThread := false;

  mFilePath := ExtractFilePath(ParamStr(0)) + 'Ladis.ini';
  if(not FileExists(mFilePath))then
  raise Exception.Create(mFilePath + ' nicht gefunden!');

  mIniFile := TIniFile.Create(mFilePath);
  mCurrEnvironment := 'TestDB';
  try
    prpDevMode := false;

    if not aInit
    then begin
      for I := 0 to Screen.FormCount - 1
      do begin
        if (Screen.Forms[i] <> Application.MainForm)
        then Screen.Forms[i].Close;
      end;//for

      if Assigned(fPA_Thread)
      then begin
        ThreadBeenden(fPA_Thread);
        mStartPA_Thread := true;
      end;//if

      if Assigned(fPA_DelThread)
      then begin
        ThreadBeenden(fPA_DelThread);
        mStartPA_DelThread := true;
      end;//if

      if Assigned(fProbeDelThread)
      then begin
        ThreadBeenden(fProbeDelThread);
        mStartProbeDelThread := true;
      end;//if

      if Assigned(fEvalDB)
      then begin
        ThreadBeenden(fEvalDB);
        mStartEvalDB:= true;
      end;//if

      if Assigned(fPbVersandOrdner)
      then begin
        ThreadBeenden(fPbVersandOrdner);
        mStartVersandOrdner:= true;
      end;//if

      if Assigned(fAutoActionThread)
      then begin
        ThreadBeenden(fAutoActionThread);
        mStartAutoActionThread := true;
      end;//if

      if (mnTestDB.Checked)
      then begin
        mCurrEnvironment := 'TestDB';
      end
      else mCurrEnvironment := 'Release';
    end//if
    else begin
      if(StrFind('LADIS_DASI',UpperCase(ParamStr(0))) = 0)
      then mCurrEnvironment := mIniFile.ReadString('Ladis','Umgebung', '');
    end;//if
//

    if Trim(mCurrEnvironment) = 'Release'
    then begin
      // Bei 'Release' mit der Echt-DB arbeiten
      FprpConnectionString01 := 'Provider=SQLOLEDB.1;Password=Winter2015!;Persist Security Info=True;User ID=ladis;Initial';
      FprpConnectionString01 := FprpConnectionString01 + ' Catalog=LadisInSQL;Data Source=10.135.50.43;Use Procedure for Prepare=1;Auto Translate=True;Packet Size=4096;Workstation ID=ESEBREPC041;Use Encryption for Data=False;Tag with column collation when possible=False';
      FprpConnectionString02 := FprpConnectionString01;
      prpDevMode := false;
    end
    else begin
      //currEnvironment := 'TestDB';
      mEntwicklungsIni := Boolean(mIniFile.ReadInteger('TestDB','Entwicklungs-Ini', 0));

      if mEntwicklungsIni
      then begin
        FprpConnectionString02 := mIniFile.ReadString('TestDB','ConnectionString', '');
        FprpConnectionString02 := 'Provider=SQLOLEDB.1;Integrated Security=SSPI;Persist Security Info=False;User ID="";Initial Catalog=LadisInSQL;Data Source=EDEUBREL0040\SQLEXPRESS;Initial File Name="";Server SPN="";Authentication="";Access Token="";';
        mServer := JclStrings.StrAfter('Data Source=',FprpConnectionString02);
        mServer := JclStrings.StrBefore(';',mServer);
        mDB := JclStrings.StrAfter('Initial Catalog=',FprpConnectionString02);
        mDB := JclStrings.StrBefore(';',mDB);
      end
      else begin
        // Test_Ladis
        FprpConnectionString02 := 'Provider=SQLOLEDB.1;Password=Winter2015!;Persist Security Info=True;User ID=ladis;Initial';
        FprpConnectionString02 := FprpConnectionString02 + ' Catalog=Test_Ladis;Data Source=10.135.50.43;Use Procedure for Prepare=1;Auto Translate=True;Packet Size=4096;Workstation ID=ESEBREPC041;Use Encryption for Data=False;Tag with column collation when possible=False';
      end;

      FprpConnectionString01 := 'Provider=SQLOLEDB.1;Password=Winter2015!;Persist Security Info=True;User ID=ladis;Initial';
      FprpConnectionString01 := FprpConnectionString01 + ' Catalog=Ladis;Data Source=10.135.50.43;Use Procedure for Prepare=1;Auto Translate=True;Packet Size=4096;Workstation ID=ESEBREPC041;Use Encryption for Data=False;Tag with column collation when possible=False';

      prpDevMode := true;
    end;
    //
  	// XF, 24.09.2018 Beginn
    // Falls andere Schlüssel in Ladis.ini...
    FprpConnectionString01 := 'Provider=SQLOLEDB.1;Persist Security Info=True';
    if not mEntwicklungsIni
    then FprpConnectionString02 := 'Provider=SQLOLEDB.1;Persist Security Info=True';

    tmpIniKey := Trim(mIniFile.ReadString(mCurrEnvironment,'Password', ''));
    FprpConnectionString01 := FprpConnectionString01 + ';Password='+tmpIniKey;

    if not mEntwicklungsIni
    then FprpConnectionString02 := FprpConnectionString02 + ';Password='+tmpIniKey;

    tmpIniKey := Trim(mIniFile.ReadString(mCurrEnvironment,'User', ''));
    FprpConnectionString01 := FprpConnectionString01 + ';User ID='+tmpIniKey;

    if not mEntwicklungsIni
    then FprpConnectionString02 := FprpConnectionString02 + ';User ID='+tmpIniKey;

    tmpIniKey := Trim(mIniFile.ReadString(mCurrEnvironment,'InitialCatalog', ''));

    if not mEntwicklungsIni
    then begin
      FprpConnectionString01 := FprpConnectionString01 + ';Initial Catalog='+tmpIniKey;
      mDB := tmpIniKey;
    end;

    tmpIniKey := Trim(mIniFile.ReadString(mCurrEnvironment,'SecondCatalog', ''));

    if not mEntwicklungsIni
    then FprpConnectionString02 := FprpConnectionString02 + ';Initial Catalog='+tmpIniKey;

    tmpIniKey := Trim(mIniFile.ReadString(mCurrEnvironment,'DataSource', ''));
    FprpConnectionString01 := FprpConnectionString01 + ';Data Source='+tmpIniKey;

    if not mEntwicklungsIni
    then begin
      FprpConnectionString02 := FprpConnectionString02 + ';Data Source='+tmpIniKey;
      mServer := tmpIniKey;
    end;//ifhen

    FprpConnectionString01 := FprpConnectionString01 + ';Use Procedure for Prepare=1';

    if not mEntwicklungsIni
    then FprpConnectionString02 := FprpConnectionString02 + ';Use Procedure for Prepare=1';

    FprpConnectionString01 := FprpConnectionString01 + ';Auto Translate=True';
    if not mEntwicklungsIni
    then FprpConnectionString02 := FprpConnectionString02 + ';Auto Translate=True';

    FprpConnectionString01 := FprpConnectionString01 + ';Packet Size=4096';

    if not mEntwicklungsIni
    then FprpConnectionString02 := FprpConnectionString02 + ';Packet Size=4096';

    FprpConnectionString01 := FprpConnectionString01 + ';Workstation ID=ESEBREPC041';
    if not mEntwicklungsIni
    then FprpConnectionString02 := FprpConnectionString02 + ';Workstation ID=ESEBREPC041';

    FprpConnectionString01 := FprpConnectionString01 + ';Use Encryption for Data=False';

    if not mEntwicklungsIni
    then FprpConnectionString02 := FprpConnectionString02 + ';Use Encryption for Data=False';

    FprpConnectionString01 := FprpConnectionString01 + ';Tag with column collation when possible=False';

    if not mEntwicklungsIni
    then FprpConnectionString02 := FprpConnectionString02 + ';Tag with column collation when possible=False';

//    tmpIniKey := Trim(mIniFile.ReadString(mCurrEnvironment,'DevelopingMode', ''));
//    prpDevMode := tmpIniKey = 'true';


    if not Assigned(DataDB)
    then DataDB :=  TDataDB.Create(self);

    if not Assigned(gMethodenManager)
    then gMethodenManager:= TMethodenManager.Create(Application);

    DataDB.MainCon.Close;
    DataDB.MainCon.Open;

    mOrgHandlerSelecTestDB := mnTestDB.OnClick;
    mnTestDB.OnClick := nil;
    mOrgHandlerSelecProduktionDB := mnProduktionDB.OnClick;
    mnProduktionDB.OnClick := nil;
    mnTestDB.Checked := prpDevMode;
    mnProduktionDB.Checked := not prpDevMode;
    mnTestDB.OnClick := mOrgHandlerSelecTestDB;
    mnProduktionDB.OnClick := mOrgHandlerSelecProduktionDB;

    if(mStartPA_Thread = true)
    then fPA_Thread := TPA_Thread.Create(Zugriff.Nummer);

    if(mStartPA_DelThread = true)
    then fPA_DelThread := TPA_DelThread.Create();

    if(mStartProbeDelThread = true)
    then fProbeDelThread := TProbeDelThread.Create();

    if (mStartEvalDB = true)
    then fEvalDB := TEvalDB.CreateEvalDB(cOnEvalDB_Info,
                                         Application.MainFormHandle,
                                         prpDevMode,
                                         Trim(Trim(Zugriff.Vorname) + ' ' + Trim(Zugriff.Nachname)),
                                         Zugriff.Nummer,
                                         PbVersandManager.OutOrdner
                                         );

    if (mStartVersandOrdner = true)
    then fPbVersandOrdner := TPbVersandOrdner.Create(PbVersandManager.OutOrdner,
                                                     TPbVersandManager.StaticGetLocalOUT,
                                                     Zugriff.Nummer,
                                                     fPbVersandManager);

//    if (mStartAutoActionThread = true)
//    then fAutoActionThread := TAutoActionThread.Create(Zugriff.Nummer);
     Statusbar2.Panels[1].Text := 'DB: ' + mServer + '\' + mDB;
  finally
    mIniFile.Free;
  end;
end;

function ShowLadisVersionInfo2(RootFolder : string; aDevMode : Boolean) : string; //KAF 08.07.2015
var
  FileName : String;
  tf: TextFile;
  f : TStringList;
begin
  Result := '';
  FileName := RootFolder + '\ladis-version-info.txt';
  // Get file contain.
  if FileExist(FileName) then
  begin
    f := TStringList.Create();
    try
      f.LoadFromFile(FileName);
      Result:=f.Text;
      f.Clear;
    finally
      f.Free;
    end;
  end;
end;


function ShowLadisVersionInfo1(aDevMode : Boolean) : string;
var
  FileName : String;
  tf: TextFile;
  f : TStringList;
  mJclFileVersionInfo : TJclFileVersionInfo;
begin
  Result := '';
  try
    mJclFileVersionInfo :=  TJclFileVersionInfo.Create(ParamStr(0));
    result := mJclFileVersionInfo.FileVersionMajor
              + '.' + StrPadLeft(mJclFileVersionInfo.FileVersionMinor, 2, '0')
              + '.' + StrPadLeft(mJclFileVersionInfo.FileVersionRelease, 2, '0')
              + '.' + mJclFileVersionInfo.FileVersionBuild;
    if aDevMode then
      result := result + ' (Test)';
  finally
    mJclFileVersionInfo.Free;
  end;
end;


procedure TMain.Checkinput(Sender: TObject; Control:integer);
begin
  case Control of
    27,
    210 : Close;
    220 : begin Clear(JobList,SizeOf(JobList)); Close; end;
    311 : Print;
  end;
end;

procedure TMain.MerkeKeyDown(Sender: TObject; var Key: Word;
                             Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(0,control);
  if control=216 then CheckJobChange(0);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TMain.AbgrenzungoffenePB1Click(Sender: TObject);
begin
  if CheckZugriffT(287)
  then begin
    if LadisJaNein('WIP starten?', TMsgDlgBtn.mbNo)
    then begin
      TWIP_Manager.StaticDoWorkInProgress();
      LadisMessage('WIP beendet!');
    end;
  end;
end;

procedure TMain.AktStat(st:string);    // wird aus den einzelnen Prg. aufgerufen
var i,j : integer;
    c : char;
begin
  if Length(st)>0 then st:=gx('1:aktuell: ')+st;
  StatusZeile.Panels[1].Text:=st;
  if Fix.FixData.Technisch
    then
      begin
        j:=0;
        for i:=1 to 100 do if JobList[i].Active>0 then j:=j+1;
        if j=1 then c:=' ' else c:='s';
        StatusZeile.Panels[2].Text:=stri(j)+gx('2: Job')+c;
      end;
end;


procedure TMain.FormCreate(Sender: TObject);
const
  cNurName = true;
var i,j : integer;
    tag,mon,jahr : word;
    PrgArt : byte;
    st, mFilePath : string;
    StartInfo : TStartAnzeige;
    mInfiFile: TInifile;
    //
    procedure StartPCnr;
    var i,j,fh,MaxPCs,control : integer;
        AutoOk, MustFrage : boolean;
        PCListe : array [1..MaxNetPCs] of PCListeType;
 //       PCListeAlt : array [1..MaxNetPCs] of PCListeTypeAlt; //MD 21.07.2011
        pcn : astring;
        fn : string;
        xfStr1, xfStr2 : string;
        xfKennung : integer;
        //
        procedure OpenNetpcliste(var fh:integer);
        var i,j : integer;
        begin
          j:=0;
          repeat
            fh:=FileOpen(fn,fmOpenReadWrite or fmShareExclusive);
            if fh=-1
             then
              begin
                Delay(1000);
                fh:=0;
                j:=j+1;
                if j>10
                  then
                    begin
                      j:=0;
                      ZurInfo(gx('3:Das Programm bekommt nach 10 Versuchen immer noch keinen Zugriff auf das Netzwerk.'));
                    end;
              end;
            if fh<0 then Delay(100);
          until fh>0;
//MD 21.07.2011 Beginn
//Neues Verfahren zur Strukturänderung der Datei NETPCVZ.NES
//Wenn erkannt wird, dass die Datei NETPCVZ.NES in einem anderen (alten) Format abgespeichert ist, dann versucht das Programm
//die Daten in dieser Struktur einzulesen. Klappt dies, werden die Daten in der neuen Struktur zurückgespeichert.
//Klappt es nicht, wird eine neue Datei in der neuen Struktur zurückgeschrieben.

          FileSeek(fh,0,0);
          i:=FileRead(fh,PCListe,SizeOf(PCListe));
          if i<SizeOf(PCListe)
            then
{              begin
//                Clear(PCListe,SizeOf(PCListe));
                FileSeek(fh,0,0);
                i:=FileRead(fh,PCListeAlt,SizeOf(PCListeAlt));
                if i=SizeOf(PCListeAlt)
                  then
                    begin
//                      Clear(PCListeAlt,SizeOf(PCListeAlt));
                      FileSeek(fh,0,0);
                      for I := 1 to MaxNetPCs do
                        Begin
                          PCListe[I].belegt     := PCListeAlt[I].belegt;
                          PCListe[I].PrgKennung := PCListeAlt[I].PrgKennung;
                          PCListe[I].Name       := PCListeAlt[I].Name;
                          PCListe[I].Mitarb     := PCListeAlt[I].Mitarb;
                          PCListe[I].Tag        := Now();
                        end;
                      FileWrite(fh,PCListe,Sizeof(PCListe));
                    end
                else
}
                  begin
                    Clear(PCListe,SizeOf(PCListe));
                    FileSeek(fh,0,0);
                    FileWrite(fh,PCListe,Sizeof(PCListe));
                    //
                    MasterTrace('00'+#09+Ups(Strip(pcn))+#09+'LaDIS');                   //XF 10.02.2015
                    //
                  end
{              end
          else
             begin
             end
}
        end;
//MD 21.07.2011 Ende
    begin
        PCNr:=0;             // im Notfall: keine PCNr, kein Programmstart
        //maxpcs:=100;       // Anzahl erlaubter Computer
        //if maxpcs>MaxNetPCs then
        //MaxPCs:=MaxNetPCs; //MS: 20.07.2018
        MaxPCs:=127;         //XF 25.10.2016
        pcn:=astring(SysInfo.Computername);      // getnetpcname;
        if Length(pcn)=0 then exit;
        VerschluesselFlag:=true; // erstmal
        fn:=Ups(Strip(NetDirVz+NetPcFile));
        Hint:=gx('5369:|Das ISEB-Verwaltungsprogramm für Labor-Daten');
        AutoOk:=false;
        if (FileExists(fn)=false) //or (FileExists(NetDirVz+NetFileFile)=false)
          then AutoOk:=true;
        repeat   // hier neu ab 21.09.04
          fh:=FileOpen(fn,fmOpenReadWrite or fmShareDenyNone);  // ohne Exclusiv
          if fh=-1
            then
              begin
                for i:=1 to Paramcount do
                  if Ups(Paramstr(i))='/CLRNET' then AutoOk:=true;  //##
                if AutoOk
                  then control:=0
                  else
                    begin
                      WinClr(gx('4:erstmaliger Start ?'));
                      WinSet(sx1(gx('5:Die Datei %1 existiert nicht.'),fn));
                      WinSet(gx('6:Dieses sollte nur beim ersten Start auftreten.'));
                      WinSet(gx('7:Soll sie erstellt werden ? '));
                      WinShowIcon(3,5,control);
                    end;
                if control=0
                  then
                    begin
                      fh:=FileCreate(fn);
                      FileClose(fh);
                      //
                      MasterTrace('01'+#09+Ups(Strip(pcn))+#09+'LaDIS');                   //XF 10.02.2015
                      //
                    end
                  else Delay(1000);
                fh:=0;
              end;
          if fh<0 then Delay(100);
        until fh>0;
        FileClose(fh);  // zunächst wieder schliessen

        OpenNetPcListe(fh);
        PrgArt:=0;
        //
        j:=0;
        xfStr2 := Ups(Strip(pcn));
        for i:=MaxPCs downto 1 do
        begin
          xfStr1 := Ups(Strip(PCListe[i].Name));
          xfKennung := PCListe[i].PrgKennung;
          if (xfStr1=xfStr2) and (xfKennung=PrgArt) then
          begin
            j:=i;
            break;
          end;
        end;
        //
        if j=0
          then    // PC steht noch nicht in der Liste
            for i:=1 to MaxPCs do
              if Length(Strip(PCListe[i].Name))=0 then
              begin j:=i; break; end;  // freien Platz suchen
        for i:=1 to ParamCount do
          if Copy(Ups(ParamStr(i)),1,6)='/PCNR='   //##
            then
              begin
                // TODO -cTMain.FormCreate: J = /PCNR ?
                if (Length(ParamStr(i)) >= 9) then
                  j:=Vali(Copy(ParamStr(i),7,3)) // Wir nehmen nur 3 Stelle
                else if (Length(ParamStr(i)) = 8) then
                  j:=Vali(Copy(ParamStr(i),7,2))
                else if (Length(ParamStr(i)) = 7) then
                  j:=Vali(Copy(ParamStr(i),7,1))
                else j := 0;
                //
                if ((j>MaxPCs) or (j<1) or (j>127)) then // Nur 128 PC!!!!
                //if ((j>MaxPCs) or (j<1) or (j>MaxNetPcs)) then // MS: 20.07.2018 250 PCs
                  j:=0
                else
                begin
                  //if Ups(Strip(PCListe[i].Name))<>Ups(pcn) //!!!!! XF eine i? ...ich glaube... muss j
                  if Ups(Strip(PCListe[j].Name))<>Ups(pcn)
                    then
                      begin
                        //
                        // XF 09.02.2015 Beginn
                        // Starten OHNE Frage, falls Extra Parameter
                        MustFrage := true;
                        if (ParamCount>i) then
                          if Copy(Ups(ParamStr(i+1)),1,6)='/FORCE' then
                          begin
                            MustFrage := false;
                            control := 0;
                          end;
                        FileClose(fh);
                        if MustFrage then
                        begin
                        // XF 09.02.2015 Ende
                        //
                          //FileClose(fh);
                          WinClr(gx('8:Start mit falscher PC-Nr.'));
                          WinSet(sx1(gx('9:Sie haben das Programm mit dem Parameter /PCNR=%1 gestartet.'),Stri(j)));
                          WinSet(sx2(gx('10:Die PC-Nr. %1 ist jedoch für den PC "%2" vorgesehen.'),Stri(j),Strip(PCListe[j].Name)));
                          WinSet(gx('11:Auf diese Weise könnte eine Doppelstart-Meldung erzeugt werden.'));
                          WinSet(gx('12:Soll dieser PC wirklich mit dieser Nummer gestartet werden ?'));
                          WinShowIcon(3,3,control);
                        end;
                        if control<>0 then exit;
                        OpenNetPcListe(fh);
                      end;
                end;
              end;
        if j=0
          then
            begin
              FileClose(fh); fh:=0;
              WinClr(gx('13:Keine Berechtigung'));
              WinSet(gx('14:Sie haben keine Berechtigung für einen weiteren Start des Programms.'));
              WinSet(gx('15:Das Programm wird nicht gestartet.'));
              WinSet(gx('16:Falls Sie einen Absturz hatten und nicht mit mehreren PCs im Netzwerk'));
              WinSet(gx('17:arbeiten, versuchen Sie einen Start mit dem Parameter /CLRNET'));
              WinSet(gx('18:Das Programm kann nicht gestartet werden.'));
              WinSet('- Der Wert für PCNR ist 0 - (Max.127)');
              WinShowIcon(0,2,i);
            end
          else
          if (PCListe[j].Belegt=1) and
              (not (Exp_Daten or FTP_Daten or FTP_Transfer or IMPORT_GLIMS
                    or INAUS_Dateien or XML_PBEXPORT or XML_PBEXPALL or LAFAKTU_BUCHUNG or fLafaktuExport or fEvalPA
                    or XML_PDFBATCH or SENDTAGPINACHDB or fTagesstatistikInDB or fRepair or fVisioImport or fOhneBefund
                    or fPrognose or fWIP or fCheck_PA_Gedruckt or fReorganisieren)) //XF 30.09.2016
          then
            begin
              FileClose(fh); fh:=0;
              WinClr(gx('19:Doppelstart auf diesem PC'));
              WinSet(gx('20:Prüfen Sie bitte, ob dieses Programm bereits'));
              WinSet(sx1(gx('21:einmal auf Ihrem PC "%1" gestartet wurde.'),pcn));
              WinSet(gx('22:Es besteht die Gefahr, dass Sie einen Doppelstart'));
              WinSet(gx('23:vornehmen und damit Daten verloren gehen können.'));
              WinSet('');
              WinSet(gx('24:Haben Sie das Programm bereits einmal gestartet ?'));
              WinShowIcon(1,5,control);
              if control=0
                then j:=0    // Doppelstart verhindern, Ausstieg
                else
                  begin
                    WinClr(gx('25:Doppelstart auf diesem PC'));
                    WinSet(gx('26:Es sieht so aus, als hätten Sie einen'));
                    WinSet(gx('27:Programm-Absturz gehabt. In diesem Falle'));
                    WinSet(gx('28:muss das Programm den "läuft bereits"-Merker'));
                    WinSet(gx('29:zurücksetzen. Sie sollten den PC einmal'));
                    WinSet(gx('30:herunterfahren und neu starten.'));
                    WinSet(gx('31:Häufig hilft dieser Versuch.'));
                    WinSet('');
                    WinSet(gx('32:Haben Sie den PC bereits neu gestartet ?'));
                    WinShowIcon(3,3,control);
                    if control=0
                      then PCListe[j].Belegt:=0  // Neustart nach Abbruch
                      else j:=0;      // Doppelstart verhindern, Ausstieg
                  end;
            end;
        if j=0
          then                  // kein PC mehr frei in der Liste, kein Start
            begin
              if fh<>0 then FileClose(fh);
              exit;
            end
          else
            if fh=0
              then OpenNetPcListe(fh);  // wurde oben geschlossen

        PCListe[j].Belegt:=1;   // 0=frei, 1=belegt, 2=andere Art...?
        PCListe[j].PrgKennung:=PrgArt;   // 0=LaDis, 1=LaFaktu, 2=LaBest
 //       PCListe[j].Tag:=Now;            //Datum und Uhrzeit des Einloggens MD 19.07.2011
        pcn:=pcn+space(20);
        move(pcn[1],PCListe[j].Name,SizeOf(PCListe[j].Name));// PC-Name eintragen

        //FileSeek(fh,0,0);
        FileSeek(fh,(j-1)*Sizeof(PCListeType),0);  // nur diesen Eintrag schreiben
        FileWrite(fh,PCListe[j],SizeOf(PCListe[j]));
        FileClose(fh);
        PCnr:=j;                // Start war erfolgreich
    end;
begin
  FExcLog := TStringlist.Create;
  Application.OnException := AppException;

//  mFilePath := ExtractFilePath(ParamStr(0)) + 'Ladis.ini';
//  if(FileExists(mFilePath))
//  then begin
//    mInfiFile:= TInifile.Create(mFilePath);
//    try
//      Memorycheckonshutdown1.Checked := Boolean(mInfiFile.ReadInteger('Ladis','ReportMemoryLeaksOnShutDown', 0));
//    finally
//      mInfiFile.Free;
//    end;
//  end;

  JclAddExceptNotifier(LogException);
  setConnectionString;

  fLogUserData := TLogUserData.Create(self);
  fInfoTextListe := TInfoTextManager.Create;
  fPbVersandManager := TPbVersandManager.Create(DataDB.VersandCon,TPbVersandManager.StaticGetLocalOUT);
  STOP_BEFEHL := false; //XF 08.05.2015
  //
  LizenzEintrag;       // allererste Vorbelegungen aus der Programmnummer heraus
  New(SprachenArray);  // anlegen
  Calls.LoadSprachenArray;
  {$I *.txt}

  StatusZeile.Panels[0].Text:='';
  Clear(FStatistik,Sizeof(FStatistik));
  HilfHandbuchEingabe.Visible:=(Legitimation<0) and (LizPrgNummer='9999    ');
  Leerstelleneintragen1.Visible:=(LizPrgNummer='9999    ') or (LizPrgNummer='11001   ');
  SprachenDebugFlag1.Visible:=Leerstelleneintragen1.Visible;
  ScreenWidth:=Screen.Width;
  ScreenHeight:=Screen.Height;
  if (ScreenWidth<600) or (ScreenWidth>2500) or
     (ScreenHeight<400) or (ScreenHeight>2048)
    then
      begin
        trace('Bildschirm-Auflösung ist '+Stri(ScreenWidth)+'x'+Stri(ScreenHeight));  //##
        ScreenWidth:=800; ScreenHeight:=600;
      end;
  Left:=Screen.Width;
  Top:=Screen.Height;  // rechts unten außerhalb des Bildschirms erzeugen
  Visible:=false;
  VorzeitigerAbbruch:=true;
  if (Paramcount=3) and (Ups(ParamStr(1))='DO_COPY')     //##
    then      // Sonderfall: xxx.exe do_copy file.upd file.exe
      begin
        Cursor:=crHourGlass;
        Application.CreateForm(TStartAnzeige,StartInfo);
        StartInfo.Label2.Caption:=gx('33:installiert das Update...');
        StartInfo.Show;
        Application.ProcessMessages;
        repeat
          Sleep(1000);  // erst einmal das Aufruf-Programm verlassen
          try
            if CopyFile(PChar(ParamStr(2)),
                        PChar(ParamStr(3)),false) // mit überschreiben
              then
                begin
                  i:=1;
                  DeleteFile(ParamStr(2));   // Original wird gelöscht  .UPD
                  ZurInfo(gx('34:Die neue Programmversion wurde eingespielt.')+#13+
                     gx('35:Sie können das Programm nun wieder wie gewohnt starten.'));
                end
              else i:=0;
          except
            i:=0;
            Delay(1000);
          end;
          if i=0
            then  // zusätzlicher Hinweis im Netzwerkbetrieb
              begin
                ZurInfo(gx('36:Das Einspielen ist nicht möglich: das Programm wird noch benutzt.'));
              end;
        until i=1;
        StartInfo.Free;
        Cursor:=crDefault;
        Application.Terminate;   // Programm unsichtbar wieder verlassen
        exit;
      end;

  Legitimation:=0;
  Application.CreateForm(TStartAnzeige,StartInfo);
  StartInfo.Label2.Caption:=gx('5370:wird gestartet...');
  StartInfo.Show;
  Application.ProcessMessages;
  HoleComputerInfos;     // holt viele System-Einstellungen (siehe sonstig.pas)
  Wfix.Gestartet:=false;
  CreateVars;            // alle wichtigen Variablen erzeugen
  if not(ProgrammCheck)  // Subs.pas: trägt die Zeiger in die Versionsdatei ein
    then exit;           // und prüft auf virenfreie Exe-Datei

  if SizeOf(FixType)<>8000     {##}
    then ZurInfo('Fix-Type ist '+Stri(SizeOf(FixType)));
  if SizeOf(WFixType)<>1000
    then ZurInfo('WFix-Type ist '+Stri(SizeOf(WFixType)));
  if SizeOf(KundenType)<>10000
    then ZurInfo('Kunden-Type ist '+Stri(SizeOf(KundenType)));
  if SizeOf(ProbenType)<>5300                                                   //MD 15.07.2013
    then ZurInfo('Proben-Type ist '+Stri(SizeOf(ProbenType)));
  if SizeOf(PruefType)<>8000													                          // war 3500 //MD 16.03.2012
    then ZurInfo('Pruef-Type ist '+Stri(SizeOf(PruefType)));
  if SizeOf(AnalyseType)<>13000
    then ZurInfo('Analyse-Type ist '+Stri(SizeOf(AnalyseType)));
  if SizeOf(StrukturType)<>100
    then ZurInfo('Struktur-Type ist '+Stri(SizeOf(StrukturType)));
  if SizeOf(ErgebnisType)<>4000
    then ZurInfo('Ergebnis-Type ist '+Stri(SizeOf(ErgebnisType)));
  if SizeOf(ErgTextType)<>4000
    then ZurInfo('ErgText-Type ist '+Stri(SizeOf(ErgTextType)));
  if SizeOf(InfoBlockType)<>5000
    then ZurInfo('ZeitTageszettel-Type ist '+Stri(SizeOf(InfoBlockType)));
  if SizeOf(PaketType)<>6000
    then ZurInfo('Paket-Type ist '+Stri(SizeOf(PaketType)));
  if SizeOf(ZugriffType)<>1000
    then ZurInfo('Zugriff-Type ist '+Stri(SizeOf(ZugriffType)));
  Application.OnHint:=nil;       {##}

  DecodeDate(Date,jahr,mon,tag);
  st:=Rights('0'+stri(tag),2)+'.'+Rights('0'+stri(mon),2)+'.'+
      Rights('0000'+stri(jahr),4);
  SetStr(st,Datum,SizeOf(Datum));
  if (DatumVali(Datum)<DatumVali(ErstellDatum)) or
     (DatumVali(Datum)>DatumVali(ErstellDatum)+23000)
    then
      begin
        ZurInfo(gx('37:Das Datum Ihres Computers ist falsch:')+#13+
                gx('38:Ihr Computer steht auf ')+Datum+#13+
                gx('39:Stellen Sie die Uhr Ihres Computers richtig ein.'));
        //exit;
      end;
  LastDruckerAnschluss:='';
  Ueberschrift:='';

  st:=ups(ExpandFileName(ParamStr(0)));
  OrigDirVz:=ExtractFilePath(st);       // Arbeitsverzeichnis festlegen
  for i:=1 to ParamCount do
    if Ups(Copy(ParamStr(i),1,3))='/D='       //##
      then OrigDirVz:=Copy(ParamStr(i),4,255);
  if Rights(OrigDirVz,1)='\' then Delete(OrigDirVz,Length(OrigDirVz),1);
  //zurinfo('OrigDirVz='+OrigDirVz);
  SetCurrentDirectory(PChar(OrigDirVz)); // muss hier ausgeführt werden
  if Rights(OrigDirVz,1)<>'\' then OrigDirVz:=OrigDirVz+'\';
  NormDirVz:=OrigDirVz;
  NetDirVz:=OrigDirVz+'NetSub';               //##
  if SysUtils.DirectoryExists(NetDirVz)=false
    then
      begin
        {$I-}
        MkDir(NetDirVz);
        {$I+}
        if ioresult=0
          then {ZurInfo('Das Netzwerk-Verzeichnis'#13+NetDirVz+
                       #13'wurde angelegt.')}
          else
            begin
              WinClr(gx('40:Fehler'));
              WinSet(gx('41:Das Netzwerk-Verzeichnis'));
              WinSet(NetDirVz);
              WinSet(gx('42:kann nicht angelegt werden.'));
              WinShowIcon(0,2,i);   // mit Stopschild und OK-Taste
              Application.Terminate; exit;  // Ohne gehts nicht...
            end;
      end
    else
      begin
        Exp_Daten:= False;                                                      //MD 07.05.2012
        FTP_Daten:= False;                                                      //MD 03.09.2013
        FTP_Transfer := false;
        XML_PBEXPORT:=False;
        XML_PBEXPALL:=False;
        INAUS_Dateien := False;
        XML_PDFBATCH := False;
        SENDTAGPINACHDB := False;
        PAKET_INIT := false;
        IMPORT_GLIMS := false;
        LAFAKTU_BUCHUNG := false;
        fLafaktuExport := false;
        fEvalPA := false;
        fCheck_PA_Gedruckt := false;
        fRepair := false;
        fVisioImport := false;
        fPrognose := false;
        fWIP := false;
        fOhneBefund := false;
        FIXPARA_PREIS_KUNDE := false;
        AUTO_ACTION := false;
        CLEAN_RESULTS := false;
        fTagesstatistikInDB := false;
        fReorganisieren := false;

        for i:=1 to ParamCount do
          begin
            st:=Ups(ParamStr(i));
            if st='/CLRNET'      //##
              then
                begin
                  KillDir(NetDirVz);
                  {$I-}
                  MkDir(NetDirVz); if ioresult<>0 then;  // erneut anlegen
                  {$I+}
                end;
//MD 07.05.2012 Beginn
            if st='/EXPORT' then Exp_Daten := True;
//MD 07.05.2012 Ende
            if st='/FTP' then FTP_Daten := True;                                //MD 03.09.2013
            if st='/FTP_TRANSFER' then FTP_Transfer := True;                    //MS 06.03.2019
            if st='/PAKET_INIT' then PAKET_INIT := True;                        //MS 11.08.2020
            if st='/IMPORT_GLIMS' then IMPORT_GLIMS := True;                    //MS 18.08.2020
            if st='/FIXPARA_PREIS_KUNDE' then FIXPARA_PREIS_KUNDE:= True;       //MS 17.12.2020
            if st='/AUTO_ACTION' then AUTO_ACTION := True;                      //MS 11.01.2021
            if st='/LAFAKTU_BUCHUNG' then LAFAKTU_BUCHUNG := True;              //MS 26.09.2022
            if st='/LAFAKTU_EXPORT' then fLafaktuExport := True;                //MS 08.03.2023
            if st='/EVAL_PA' then fEvalPA := True;                              //MS 24.04.2023
            if st='/REPARATUR' then fRepair:= True;                             //MS 01.06.2023
            if st='/VISIO_IMPORT' then fVisioImport:= True;                     //MS 05.07.2023
            if st='/OHNE_BEFUND' then fOhneBefund := True;                      //MS 03.01.2024
            if st='/PROGNOSE' then fPrognose := True;                           //MS 01.02.2024
            if st='/WIP' then fWIP:= True;                                      //MS 01.04.2025
            if st='/CHECK_PA_GEDRUCKT' then fCheck_PA_Gedruckt := true;         //MS 01.09.2025

//XF 17.12.2014 Beginn
            if st='/UPLOAD-IO-LAB' then INAUS_Dateien := True;
//XF 17.12.2014 Ende
            if st='/XML-PBEXPORT' then XML_PBEXPORT := True;                    //XF 19.01.2016
            if st='/XML-PBEXPALL' then XML_PBEXPALL := True;                    //XF 19.01.2016
            if st='/XML-PDFBATCH' then XML_PDFBATCH := True;                    //XF 12.05.2017
            if st='/SEND-PIS2DB' then SENDTAGPINACHDB := True;                  //XF 18.11.2019
            if st='/CLEAN_RESULTS' then CLEAN_RESULTS := True;                  //MS 02.11.2021
            if SameText(st,'/TagesstatistikInBB') then fTagesstatistikInDB := True;       //MS 07.06.2022
            if SameText(st,'/Reorganisieren') then fReorganisieren := True;               //MS 27.05.2026

            //
            if (st='/?') or (st='/H')  //##
              then
                begin
                  WinClr(gx('43:Start-Info'));
                  WinSet(gx('44:Folgende Parameter können beim Start angegeben werden:'));
                  WinSet(gx('45:  /D=path  benutzt die Daten im Verzeichnis path'));
                  WinSet(gx('46:  /PCNR=2  setzt die PCNr auf den angegebenen Wert (z.B. 2)'));
                  WinSet(gx('47:  /L=DE    benutzt die Sprachendatei DE'));
                  WinSet(gx('48:  /?       gibt diesen Hilfetext aus'));
                  WinSet('  ...');
                  WinSet('Neue Parameter:');
                  WinSet('   /EXPORT ');
                  WinSet('   /FTP ');
                  WinSet('   /UPLOAD-IO-LAB ');
                  WinSet('   /XML-PBEXPORT   Export Prüfbericht als XML');
                  WinSet('   /XML-PBEXPALL   Export PB als XML auch wenn die ganze PI nicht geschlossen');
                  WinSet('                    ist. Muss mit /XML-PBEXPORT sein.');
                  WinSet('   /XML-PDFBATCH   PB als PDF Exportieren');
                  WinShowIcon(0,1,j);
                end;
          end;
      end;

    // MS 15.07.2021
    // Zum An- und Ab-schalten von Aktionen, die nur im Normalbetrieb gebraucht werden
    NORMAL_RUN := not Exp_Daten
                  and not FTP_Daten
                  and not FTP_Transfer
                  and not XML_PBEXPORT
                  and not XML_PBEXPALL
                  and not INAUS_Dateien
                  and not XML_PDFBATCH
                  and not SENDTAGPINACHDB
                  and not PAKET_INIT
                  and not IMPORT_GLIMS
                  and not LAFAKTU_BUCHUNG
                  and not fLafaktuExport
                  and not fEvalPA
                  and not fCheck_PA_Gedruckt
                  and not fRepair
                  and not fVisioImport
                  and not fOhneBefund
                  and not fPrognose
                  and not fWIP
                  and not FIXPARA_PREIS_KUNDE
                  and not CLEAN_RESULTS
                  and not AUTO_ACTION
                  and not fTagesstatistikInDB
                  and not fReorganisieren;

  NetDirVz:=NetDirVz+'\';
  NormDirVz:=OrigDirVz;
  if (FileExist(OrigDirVz+'INSTALL\SETUP.EXE')) and (FileExist(OrigDirVz+'VERSION')=false) //##
    then   // erstmaliger Start nach der Installation
      begin
        KillDir(OrigDirVz+'INSTALL');  //## löschen des Verzeichnisses
      end;

  if FileExists(OrigDirVz+'INTERUP3.EXE')
    then
      if CopyFile(PChar(OrigDirVz+'INTERUP3.EXE'),PChar(OrigDirVz+'INTERUP.EXE'),false)
        then DeleteFile(OrigDirVz+'INTERUP3.EXE');
  UpdateInternet.Visible:=FileExists('INTERUP.EXE');  {##}
  if FileExists('Update.exe')
    then DeleteFile('Update.exe');  // vom letzten Update übriggeblieben
  if FileExists(NormDirVz+'FIXDATEN.DES')=false       {##}
    then
      begin
        WinClr(gx('49:ISEB-LaDIS: Programmstart nicht möglich'));
        WinSet(gx('50:Im angegebenen Verzeichnis sind keine Daten vorhanden!'));
        WinSet(gx('51:Überprüfen Sie Ihre Installation...'));
        WinShowIcon(0,2,i);
        Application.Terminate;
        OnDestroy:=nil;
        exit;
      end;
  Fix:=TFix.Create;      // Fixdaten für das gesamte Programm instanzieren
  Fix.Load;              // aus Mand0 bzw. aus Startverzeichnis

  //
  if ParamCount=0 then   // XF 25.10.2016 wir starten NICTH LaDIS OHNE Parameter
  begin
    WinClr('Please find a valid PCNumber to start LaDIS.');
    WinSet('TP or XF can provide a valid number');
    WinSet('Do not start a non-configured program.');
    WinShowIcon(0,2,i);
    Application.Terminate;
    exit;
  end;
  //
  StartPcNr;      // PCnr holen und für gesamten Programmlauf merken

  if PCnr<=0      // Abbruch-Kriterien bereits im Dialog abgeklärt
    then
      begin
        Application.Terminate;
        exit;
      end;
  //if PcNr>99        //XF 15.01.2016
  if PcNr>MaxNetPCs
      then
        begin
          ZurInfo(gx('52:Die PC-Nr muss zwischen 1 und 200 sein!'));
          OnDestroy:=nil;
          Application.Terminate;
          exit;
        end;
  LoadWFix;         // eigene Datei nur für diesen PC, immer im Hauptverzeichnis
  WFix.Gestartet:=true;
// an diieser Stelle ist die Arbeitstation bekannt und alle Pfade sind eingestellt.
// Daher kann hier eine Tabellenlängenänderung stattfinden. Diese muss vor der eigentlich Prüfung, ob
// eine Reorganisation erfolgen muss, durchgeführt werden.
  Visible:=false;    // Formular noch nicht anzeigen
  Scaled:=false;
  Left:=-Width;
  StartInfo.Free;
  //if NeueVersionIstDa then exit;  // nicht richtig starten, aber Update einlesen
  VorzeitigerAbbruch:=false;
  // weitere Reihenfolge: zwangsweise OnShow, dann OnActivate,
  // automatisch Visible setzen und anzeigen,
  // dann zurück zum Hauptprogramm, dann Run usw.

  lblLadisVersionInfo.Caption:= ShowLadisVersionInfo2(NormDirVz, prpDevMode); //KAF 08.07.2015
  Statusbar2.Panels[0].Text := ShowLadisVersionInfo1(prpDevMode);
//  Statusbar2.Panels[1].Text := ShowLadisVersionInfo1(prpDevMode);
  //
  Trace('LOG-IN. LaDIS started using ' + Paramstr(0));
  //
  if (not Exp_Daten) and                                                        //XF 23.03.2017
     (not FTP_Daten) and
     (not FTP_Transfer)and
     (not fTagesstatistikInDB) and
     (not INAUS_Dateien) and
     (not XML_PBEXPORT) and
     (not XML_PDFBATCH) and
     (not IMPORT_GLIMS) and
     (not LAFAKTU_BUCHUNG)and
     (not fLafaktuExport) and
     (not fEvalPA) and
     not fCheck_PA_Gedruckt and
     not fRepair and
     not fReorganisieren and
     not fVisioImport and
     not fOhneBefund and
     not fPrognose and
     not fWIP and
     (not AUTO_ACTION) and
     (not PAKET_INIT) and
     (not SENDTAGPINACHDB) then
    CheckReorganisierung;
end;

procedure TMain.SilentReorganisation;
var
  mMessageReceiver: TMessageReceiver;
begin
  mMessageReceiver:= TMessageReceiver.CreateMessageReceiver();
  try
    Reorganisieren(now,
                   false, // aMitFrage,
                   true, //aMitCheck,
                   true, //aQuiet
                   mMessageReceiver // MessageReceiver
                   );
  finally
    mMessageReceiver.Free;
  end;
end;

procedure TMain.ReorgCheck1Click(Sender: TObject);
begin
  SilentReorganisation;
end;

procedure TMain.RGAnlagesimulieren1Click(Sender: TObject);
begin
  TLafaktuManager.StaticDoRechnungPA;
end;

procedure TMain.Run;
var i : integer;
    w1,w2,w3,w4 : dword;
    st : string;
    pc : PChar;
    Passwort : TPasswort;
    control : integer;
    MustReorg : boolean;
    snr: integer;                                                               //MD 07.05.2012
    fs: TFileStream;                                                            //MD 07.05.2012
    found: boolean;                                                             //MD 07.05.2012
    Stl: TStringList;                                                           //MD 12.10.2012
    mPbOutOrdner : string;

    procedure AddMenuitems;
    var sn : integer;
        fs : TFilestream;
        FPSatz : ParaFixType;
        VPSatz : ParaVarType;
        WPSatz : ParaWerType;
        Item : TMenuItem;
        Procedure Tabellenänderung_ParaWer;
        var i, fh, sn: Integer;
            fs, fn: TFilestream;
            Wp_alt: ParaWerType_alt;
            Wp : ParaWerType;
            Stl: TStringList;

        begin
          for sn:=1 to 99 do
            if FileExists(NormDirVz+'DEFWP'+Stri(sn)+'.DES')     //##
              then
                begin
                  fs:=TFilestream.Create(NormDirVz+'DEFWP'+Stri(sn)+'.DES',fmOpenReadWrite or fmShareDenyNone);
                  if fs.Size mod sizeof(ParaWerType) > 0
                    then
                      begin
                        fh:= FileCreate(NormDirVz+'DEFWP'+Stri(sn)+'_N.DES');
                        fileclose(fh);
                        if fh > 0
                          then
                            begin
                              fn:=TFilestream.Create(NormDirVz+'DEFWP'+Stri(sn)+'_N.DES',fmOpenReadWrite or fmShareDenyNone);
                              fn.Size:= 0;
                              Stl:=TStringlist.Create;
                              for i := 0 to (fs.Size div sizeof(ParaWerType_Alt))-1 do
                                begin
                                  fs.Position:= i * sizeof(Wp_Alt);
                                  fs.Read(Wp_alt,sizeof(Wp_Alt));
                                  //Hier die Variablen zur Nestrukturierung umkopieren
                                  clear(Wp,SizeOf(Wp));
                                  //move(wp_alt,wp,SizeOf(wp_alt));
                                  Wp.Nummer:= Wp_alt.Nummer;
                                  stl.Add(strip(Wp_alt.TextD));
                                  SetStlToBuffer(Wp.TextD,sizeOf(Wp.TextD),Stl);
                                  Stl.Clear;
                                  stl.Add(Strip(Wp_alt.TextE));
                                  SetStlToBuffer(Wp.TextE,sizeOf(Wp.TextE),Stl);
                                  Stl.Clear;
                                  Wp.deaktiviert:= wp_alt.deaktiviert;
                                  Wp.rwFlag:= Wp_alt.rwFlag;
                                  Wp.ZusWert:= wp_alt.ZusWert;
                                  clear(wp.Reserve,sizeOf(wp.Reserve));

                                  fn.Position := i * SizeOf(wp);
                                  fn.Write(wp,Sizeof(wp));
                                end;
                              Stl.Free;
                              fn.Free;
                            end;
                      end;
                  fs.Free;
                  RenameFile(NormDirVz+'DEFWP'+Stri(sn)+'.DES', NormDirVz+'DEFWP'+Stri(sn)+'_ALT.DES');
                  RenameFile(NormDirVz+'DEFWP'+Stri(sn)+'_N.DES', NormDirVz+'DEFWP'+Stri(sn)+'.DES');
                end;
        end;

        Procedure Tabellenänderung_ParaVar;
        var i, fh, sn: Integer;
            fs, fn: TFilestream;
            Vp_alt: ParaVarType_alt;
            Vp : ParaVarType;
            Stl: TStringList;

        begin
          for sn:=1 to 99 do
            if FileExists(NormDirVz+'DEFVP'+Stri(sn)+'.DES')     //##
              then
                begin
                  fs:=TFilestream.Create(NormDirVz+'DEFVP'+Stri(sn)+'.DES',fmOpenReadWrite or fmShareDenyNone);
                  if fs.Size mod sizeof(ParaWerType) > 0
                    then
                      begin
                        fh:= FileCreate(NormDirVz+'DEFVP'+Stri(sn)+'_N.DES');
                        fileclose(fh);
                        if fh > 0
                          then
                            begin
                              fn:=TFilestream.Create(NormDirVz+'DEFVP'+Stri(sn)+'_N.DES',fmOpenReadWrite or fmShareDenyNone);
                              fn.Size:= 0;
                              Stl:=TStringlist.Create;
                              for i := 0 to (fs.Size div sizeof(ParaVarType_Alt))-1 do
                                begin
                                  fs.Position:= i * sizeof(Vp_Alt);
                                  fs.Read(Vp_alt,sizeof(Vp_Alt));
                                  //Hier die Variablen zur Nestrukturierung umkopieren
                                  clear(Vp,SizeOf(Vp));
                                  //move(wp_alt,wp,SizeOf(wp_alt));
                                  Vp.Nummer:= Vp_alt.Nummer;
                                  stl.Add(strip(Vp_alt.TextD));
                                  SetStlToBuffer(Vp.TextD,sizeOf(Vp.TextD),Stl);
                                  Stl.Clear;
                                  stl.Add(Strip(Vp_alt.TextE));
                                  SetStlToBuffer(Vp.TextE,sizeOf(Vp.TextE),Stl);
                                  Stl.Clear;
                                  Vp.deaktiviert:= Vp_alt.deaktiviert;
                                  Vp.rwFlag:= Vp_alt.rwFlag;
                                  clear(Vp.Reserve,sizeOf(Vp.Reserve));

                                  fn.Position := i * SizeOf(Vp);
                                  fn.Write(Vp,Sizeof(Vp));
                                end;
                              Stl.Free;
                              fn.Free;
                            end;
                      end;
                  fs.Free;
                  RenameFile(NormDirVz+'DEFVP'+Stri(sn)+'.DES', NormDirVz+'DEFVP'+Stri(sn)+'_ALT.DES');
                  RenameFile(NormDirVz+'DEFVP'+Stri(sn)+'_N.DES', NormDirVz+'DEFVP'+Stri(sn)+'.DES');
                end;
        end;

    begin
      for sn:=1 to 99 do
        if FileExists(NormDirVz+'DEFFP'+Stri(sn)+'.DES')     //##
          then
            begin
              OpenParaFix(sn,fs);
              LoadParaFix(0,FPSatz,fs);
              fs.Free;
              Item:=TMenuItem.Create(DefinitionvonfestenParameterlisten1);
              Item.Caption:=Stri(sn)+ ' ' +Strip(FPSatz.TextD);
              Item.Tag:=sn;
              Item.OnClick:=ParameterFixEingabeClick;
              DefinitionvonfestenParameterlisten1.Add(Item);
            end;

      stl:= TStringList.Create;                                                 //MD 12.10.2012

      if Fix.FixData.LetztesPrgDat<DatumGeti(17,10,2012)                        //MD 17.10.2012
        then Tabellenänderung_ParaVar;                                          //MD 17.10.2012


      for sn:=1 to 99 do
        if FileExists(NormDirVz+'DEFVP'+Stri(sn)+'.DES')     //##
          then
            begin
              OpenParaVar(sn,fs);
              LoadParaVar(0,VPSatz,fs);
              fs.Free;
              Stl.Clear;                                                        //MD 17.10.2012
              GetStlfromBuffer(VPSatz.TextD,Sizeof(VPSatz.TextD),Stl);          //MD 17.10.2012
              Item:=TMenuItem.Create(DefinitionvonvariablenParameterlisten1);
              if Stl.Count>0 then Item.Caption:=Stri(sn)+ ' ' +Strip(Stl[0])    //MD 17.10.2012
                             else Item.Caption:=Stri(sn);
              Item.Tag:=sn;
              Item.OnClick:=ParameterVarEingabeClick;
              DefinitionvonvariablenParameterlisten1.Add(Item);
            end;

      if Fix.FixData.LetztesPrgDat<DatumGeti(11,10,2012)                        //MD 12.10.2012
        then Tabellenänderung_ParaWer;                                          //MD 12.10.2012


      for sn:=1 to 99 do
        if FileExists(NormDirVz+'DEFWP'+Stri(sn)+'.DES')     //##
          then
            begin
              OpenParaWer(sn,fs);
              LoadParaWer(0,WPSatz,fs);
              fs.Free;                                                          //MD 12.10.2012
              Stl.Clear;                                                        //MD 12.10.2012
              GetStlfromBuffer(WPSatz.TextD,Sizeof(WPSatz.TextD),Stl);          //MD 12.10.2012
              Item:=TMenuItem.Create(DefinitionvonWertelisten1);
              if Stl.Count>0 then Item.Caption:=Stri(sn)+ ' ' +Strip(Stl[0])    //MD 12.10.2012
                             else Item.Caption:=Stri(sn);
              Item.Tag:=sn;
              Item.OnClick:=ParameterWerEingabeClick;
              DefinitionvonWertelisten1.Add(Item);
            end;

     Stl.Free;                                                                  //MD 12.10.2012
    end;
    procedure DatenVerschluesseln;   {##}
    var i : integer;
        procedure Bearbeite(fn:string; Len:integer);
        var i : integer;
            fs : TFilestream;
            buf : array [1..15000] of byte;
        begin
          fs:=TFilestream.Create(NormDirVz+fn,fmOpenReadWrite or fmShareDenyNone);
          for i:=0 to (fs.Size div Len)-1 do
            begin
              fs.Position:=i*Len;
              fs.Read(buf,Len);
              VerschluesselnBuf(buf,Len);
              fs.Position:=i*Len;
              fs.Write(buf,Len);
            end;
          fs.Free;
        end;
    begin
      Bearbeite('PROBEN.DES',Sizeof(ProbenType));
      Bearbeite('PRUEF.DES',Sizeof(PruefType));
      Bearbeite('PVPROB.DES',Sizeof(ProbenType));
      Bearbeite('PERSON.DES',Sizeof(ZugriffType));
      Bearbeite('DEFANALY.DES',Sizeof(AnalyseType));
      Bearbeite('DEFSTRUK.DES',Sizeof(StrukturType));
      Bearbeite('METHODE.DES',Sizeof(MethodeType));
      Bearbeite('KUNDEN.DES',Sizeof(KundenType));
      Bearbeite('LIEFER.DES',Sizeof(KundenType));
      Bearbeite('ADRESS.DES',Sizeof(KundenType));
      Bearbeite('PAKET.DES',Sizeof(PaketType));
      Bearbeite('FAKTU.DES',Sizeof(FaktuType));
      Bearbeite('ERGEBNIS.DES',Sizeof(ErgebnisType));
      Bearbeite('ERGTEXT.DES',Sizeof(ErgTextType));
      Bearbeite('INFO.DES',Sizeof(InfoBlockType));
      Bearbeite('INFODEF.DES',Sizeof(InfoDefType));
      for i:=1 to 12 do
        if FileExists(NormDirVz+'PROB10'+Rights('0'+Stri(i),2)+'.DES')
          then
            begin
              Bearbeite('PROB10'+Rights('0'+Stri(i),2)+'.DES',Sizeof(ProbenType));
              Bearbeite('PRUF10'+Rights('0'+Stri(i),2)+'.DES',Sizeof(PruefType));
            end;
    end;                             {##}
    procedure DatumUmsetzen;
    var i,k : integer;
        fn : string;
        fs : TFilestream;
        PSatz : ProbenType;
    begin
      fn:='PROBEN.DES';
      fs:=TFilestream.Create(fn,fmOpenReadWrite or fmShareDenyNone);
      for k:=0 to (fs.Size div Sizeof(PSatz))-1 do
        begin
          fs.Position:=k*Sizeof(PSatz);
          fs.Read(PSatz,Sizeof(PSatz));
          PSatz.PIDat:=DatumVali(DatumStri(PSatz.PiDat));
          for i:=1 to 10 do
            begin
              PSatz.PruefAuftrag[i].TerminDat:=DatumVali(DatumStri(PSatz.PruefAuftrag[i].TerminDat));
              PSatz.PruefAuftrag[i].TerminZeit:=DatumVali(DatumStri(PSatz.PruefAuftrag[i].TerminZeit));
            end;
          fs.Position:=k*Sizeof(PSatz);
          fs.Write(PSatz,Sizeof(PSatz));
        end;
    end;
    procedure ProbendateiLoeschen;
    var i : integer;
        sr : TSearchRec;
        Stl : TStringlist;
    begin
      Stl:=TStringlist.Create;
      if FindFirst(NormDirVz+'PRO*.DES',faAnyfile,sr)=0
        then
          repeat
            Stl.Add(Strip(sr.Name));
          until FindNext(sr)<>0;
      FindClose(sr);
      if FindFirst(NormDirVz+'PRO*.VES',faAnyfile,sr)=0
        then
          repeat
            Stl.Add(Strip(sr.Name));
          until FindNext(sr)<>0;
      FindClose(sr);
      if FindFirst(NormDirVz+'PRU*.DES',faAnyfile,sr)=0
        then
          repeat
            Stl.Add(Strip(sr.Name));
          until FindNext(sr)<>0;
      FindClose(sr);
      if FindFirst(NormDirVz+'PRU*.VES',faAnyfile,sr)=0
        then
          repeat
            Stl.Add(Strip(sr.Name));
          until FindNext(sr)<>0;
      FindClose(sr);
      if FindFirst(NormDirVz+'PRP*.VES',faAnyfile,sr)=0
        then
          repeat
            Stl.Add(Strip(sr.Name));
          until FindNext(sr)<>0;
      FindClose(sr);
      for i:=0 to Stl.Count-1 do
        DeleteFile(Stl[i]);
      Stl.Free;
    end;
//MD 16.03.2012 Beginn
	Procedure Tabellenlängenänderung;
  var i, fh, m, j: Integer;
  		fs, fn: TFilestream;
      mj: astring;
//      buf: array [1..15000] of byte;
//      f : File;
      pr_alt: PruefType_alt;
      pr :PruefType;

  begin
//Prüfergebnis- Tabelle
//		clear(buf,SizeOf(buf));
   	fs:=TFilestream.Create(NormDirVz+'SAMPLES\PRUEF.DES',fmOpenReadWrite or fmShareDenyNone);
    if fs.Size mod sizeof(PruefType) > 0
      then
        begin
  		    fh:= FileCreate(NormDirVz+'SAMPLES\PRUEF_N.DES');
 					fileclose(fh);
 					if fh > 0
            then
  					 	begin
						   	fn:=TFilestream.Create(NormDirVz+'SAMPLES\PRUEF_N.DES',fmOpenReadWrite or fmShareDenyNone);
                fn.Size:= 0;
             		for i := 0 to (fs.Size div sizeof(PruefType_Alt))-1 do
               		begin
 	                  fs.Position:= i * sizeof(Pr_Alt);
   		              fs.Read(pr_alt,sizeof(Pr_Alt));
//Hier die Variablen zur Nestrukturierung umkopieren
										//clear(pr_alt,SizeOf(pr_Alt));
										//move(buf,pr_alt,SizeOf(pr_Alt));
                    EntschluesselnBuf(pr_alt, SizeOf(pr_alt));
                    clear(pr,SizeOf(pr));
                    move(pr_alt,pr,SizeOf(pr_alt));
                    pr.VersDatum:=pr_alt.VersDatum;
                    pr.ErgebnisTextNrArr[1]:=pr_alt.ErgebnisTextNr;
                    pr.ErgebnisTextNrArr[2]:=pr_alt.ErgebnisTextNrArr[2];
                    pr.ErgebnisTextNrArr[3]:=pr_alt.ErgebnisTextNrArr[3];
                    pr.ErgebnisTextNrArr[4]:=pr_alt.ErgebnisTextNrArr[4];
                    pr.ErgebnisTextNrArr[5]:=pr_alt.ErgebnisTextNrArr[5];
                    clear(pr.Reserve,sizeOf(pr.Reserve));
                    clear(pr.Reserve1,sizeOf(pr.Reserve1));
                    VerschluesselnBuf(pr, SizeOf(pr));
       		          fn.Position := i * SizeOf(Pr);
           		      fn.Write(pr,Sizeof(Pr));
               		end;
			        	fn.Free;
           		end;
	      fs.Free;
		  	RenameFile(NormDirVz+'SAMPLES\PRUEF.DES', NormDirVz+'SAMPLES\ALT_PRUEF.DES');
		  	RenameFile(NormDirVz+'SAMPLES\PRUEF_N.DES', NormDirVz+'SAMPLES\PRUEF.DES');
//Nun die Dateien PRUFxxxx.DES in gleicher Weise bearbeiten

	      M:=1; J:=10;                                                            //Startmonat und -jahr festlegen
  	    while j < 30 do
    	    begin
            mj:= stri(j) + Rights('00'+ stri(m),2);
          	if Fileexists(NormDirVz+'SAMPLES\PRUF'+mj+'.DES') then
            	begin
					   		fs:=TFilestream.Create(NormDirVz+'SAMPLES\PRUF'+mj+'.DES',fmOpenReadWrite or fmShareDenyNone);
			  		    fh:= FileCreate(NormDirVz+'SAMPLES\PRUEF_N.DES');
 								fileclose(fh);
 								if fh > 0 then
  							 	begin
								   	fn:=TFilestream.Create(NormDirVz+'SAMPLES\PRUEF_N.DES',fmOpenReadWrite or fmShareDenyNone);
                    fn.Size:= 0;
        	  	   		for i := 0 to (fs.Size div sizeof(PruefType_Alt))-1 do
          	  	   		begin
		 	                  fs.Position:= i * sizeof(Pr_Alt);
   				              fs.Read(pr_alt,sizeof(Pr_Alt));
                        //Hier die Variablen zur Nestrukturierung umkopieren
                        //clear(pr_alt,SizeOf(pr_Alt));
                        //move(buf,pr_alt,SizeOf(pr_Alt));
        		            EntschluesselnBuf(pr_alt, SizeOf(pr_alt));
            		        clear(pr,SizeOf(pr));
                		    move(pr_alt,pr,SizeOf(pr_alt));
                        pr.VersDatum:=pr_alt.VersDatum;
		                    pr.ErgebnisTextNrArr[1]:=pr_alt.ErgebnisTextNr;
    		                pr.ErgebnisTextNrArr[2]:=pr_alt.ErgebnisTextNrArr[2];
        		            pr.ErgebnisTextNrArr[3]:=pr_alt.ErgebnisTextNrArr[3];
            		        pr.ErgebnisTextNrArr[4]:=pr_alt.ErgebnisTextNrArr[4];
                		    pr.ErgebnisTextNrArr[5]:=pr_alt.ErgebnisTextNrArr[5];
		                    clear(pr.Reserve,sizeOf(pr.Reserve));
    		                clear(pr.Reserve1,sizeOf(pr.Reserve1));
        		            VerschluesselnBuf(pr, SizeOf(pr));
		       		          fn.Position := i * SizeOf(Pr);
                        fn.Write(pr,Sizeof(Pr));
                      end;
					        	fn.Free;
	           			end;
                fs.Free;
    				  	RenameFile(NormDirVz+'SAMPLES\PRUF'+mj+'.DES', NormDirVz+'SAMPLES\ALT_PRUF'+mj+'.DES');
    				  	RenameFile(NormDirVz+'SAMPLES\PRUEF_N.DES', NormDirVz+'SAMPLES\PRUF'+mj+'.DES');
            	end;
            m:= m+ 1;
      	  	if M >12 then begin j:=j + 1; m:= 1; end;
        	end;
      end
	else
  	fs.Free;

//weitere Tabellen hier anfügen
  end;
//MD 16.03.2012 Ende
//MD 15.07.2013 Beginn
	Procedure ProbenTabellenlängenänderung;
  var i, fh, m, j: Integer;
  		fs, fn: TFilestream;
      mj: astring;
      pr_alt: ProbenType_alt;
      pr :ProbenType;

  begin
   	fs:=TFilestream.Create(NormDirVz+'SAMPLES\PROBEN.DES',fmOpenReadWrite or fmShareDenyNone);
    if fs.Size mod sizeof(ProbenType) > 0
      then
        begin
  		    fh:= FileCreate(NormDirVz+'SAMPLES\PROBEN_N.DES');
 					fileclose(fh);
 					if fh > 0
            then
  					 	begin
						   	fn:=TFilestream.Create(NormDirVz+'SAMPLES\PROBEN_N.DES',fmOpenReadWrite or fmShareDenyNone);
                fn.Size:= 0;
             		for i := 0 to (fs.Size div sizeof(ProbenType_Alt))-1 do
               		begin
 	                  fs.Position:= i * sizeof(Pr_Alt);
   		              fs.Read(pr_alt,sizeof(Pr_Alt));
                    EntschluesselnBuf(pr_alt, SizeOf(pr_alt));
                    clear(pr,SizeOf(pr));
                    move(pr_alt,pr,SizeOf(pr_alt));
                    clear(pr.Reserve,sizeOf(pr.Reserve));
                    VerschluesselnBuf(pr, SizeOf(pr));
       		          fn.Position := i * SizeOf(Pr);
           		      fn.Write(pr,Sizeof(Pr));
               		end;
			        	fn.Free;
           		end;
	      fs.Free;
		  	RenameFile(NormDirVz+'SAMPLES\PROBEN.DES', NormDirVz+'SAMPLES\ALT_PROBEN.DES');
		  	RenameFile(NormDirVz+'SAMPLES\PROBEN_N.DES', NormDirVz+'SAMPLES\PROBEN.DES');
//Nun die Dateien PROBxxxx.DES in gleicher Weise bearbeiten

	      M:=5; J:=18;                                                            //Startmonat und -jahr festlegen
  	    while j < 30 do
    	    begin
            mj:= stri(j) + Rights('00'+ stri(m),2);
          	if Fileexists(NormDirVz+'SAMPLES\PROB'+mj+'.DES') then
            	begin
					   		fs:=TFilestream.Create(NormDirVz+'SAMPLES\PROB'+mj+'.DES',fmOpenReadWrite or fmShareDenyNone);
			  		    fh:= FileCreate(NormDirVz+'SAMPLES\PROBEN_N.DES');
 								fileclose(fh);
 								if fh > 0 then
  							 	begin
								   	fn:=TFilestream.Create(NormDirVz+'SAMPLES\PROBEN_N.DES',fmOpenReadWrite or fmShareDenyNone);
                    fn.Size:= 0;
        	  	   		for i := 0 to (fs.Size div sizeof(PruefType_Alt))-1 do
          	  	   		begin
		 	                  fs.Position:= i * sizeof(Pr_Alt);
   				              fs.Read(pr_alt,sizeof(Pr_Alt));
        		            EntschluesselnBuf(pr_alt, SizeOf(pr_alt));
            		        clear(pr,SizeOf(pr));
                		    move(pr_alt,pr,SizeOf(pr_alt));
		                    clear(pr.Reserve,sizeOf(pr.Reserve));
        		            VerschluesselnBuf(pr, SizeOf(pr));
		       		          fn.Position := i * SizeOf(Pr);
                        fn.Write(pr,Sizeof(Pr));
                      end;
					        	fn.Free;
	           			end;
                fs.Free;
    				  	RenameFile(NormDirVz+'SAMPLES\PROB'+mj+'.DES', NormDirVz+'SAMPLES\ALT_PROB'+mj+'.DES');
    				  	RenameFile(NormDirVz+'SAMPLES\PROBEN_N.DES', NormDirVz+'SAMPLES\PROB'+mj+'.DES');
            	end;
            m:= m+ 1;
      	  	if M >12 then begin j:=j + 1; m:= 1; end;
        	end;

        	fs:=TFilestream.Create(NormDirVz+'SAMPLES\PVPROB.DES',fmOpenReadWrite or fmShareDenyNone);
          if fs.Size mod sizeof(ProbenType) > 0
            then
              begin
                fh:= FileCreate(NormDirVz+'SAMPLES\PROBEN_N.DES');
                fileclose(fh);
                if fh > 0
                  then
                    begin
                      fn:=TFilestream.Create(NormDirVz+'SAMPLES\PROBEN_N.DES',fmOpenReadWrite or fmShareDenyNone);
                      fn.Size:= 0;
                      for i := 0 to (fs.Size div sizeof(ProbenType_Alt))-1 do
                        begin
                          fs.Position:= i * sizeof(Pr_Alt);
                          fs.Read(pr_alt,sizeof(Pr_Alt));
                          EntschluesselnBuf(pr_alt, SizeOf(pr_alt));
                          clear(pr,SizeOf(pr));
                          move(pr_alt,pr,SizeOf(pr_alt));
                          clear(pr.Reserve,sizeOf(pr.Reserve));
                          VerschluesselnBuf(pr, SizeOf(pr));
                          fn.Position := i * SizeOf(Pr);
                          fn.Write(pr,Sizeof(Pr));
                        end;
                      fn.Free;
                    end;
              end;
          fs.Free;
          RenameFile(NormDirVz+'SAMPLES\PVPROB.DES', NormDirVz+'SAMPLES\ALT_PVPROB.DES');
          RenameFile(NormDirVz+'SAMPLES\PROBEN_N.DES', NormDirVz+'SAMPLES\PVPROB.DES');

      end
	else
  	fs.Free;

  end;

  Procedure ProbenTabellenlängenänderung01;
  var i, fh, m, j: Integer;
  		fs, fn: TFilestream;
      mj: astring;
//      pr_alt: ProbenType_Bis_02042020;
      pr_alt: ProbenTypeAb02042020;
      pr :ProbenType;
      // ---------------
      procedure Kopiere(aQuelle : ProbenTypeAb02042020; var aZiel : ProbenType);
//      procedure Kopiere(aQuelle : ProbenType_Bis_02042020; var aZiel : ProbenType);
      var
        i : integer;
      begin
        Clear(aZiel,SizeOf(aZiel));
        aZiel.PIDat := aQuelle.PIDat;
        aZiel.PILfd := aQuelle.PILfd;
        aZiel.KundenNummer0 := aQuelle.KundenNummer0;
        aZiel.KundenNummer1 := aQuelle.KundenNummer1;
        aZiel.KundenNummer2 := aQuelle.KundenNummer2;
        aZiel.KopieNr := aQuelle.KopieNr;
        aZiel.StrukturKey := aQuelle.StrukturKey;
        aZiel.Abgeschlossen := aQuelle.Abgeschlossen;
        aZiel.Gesamtergebnis := aQuelle.Gesamtergebnis;
        aZiel.VorlaeufigKz := aQuelle.VorlaeufigKz;
        aZiel.PVDat := aQuelle.PVDat;
        aZiel.PVLfd := aQuelle.PVLfd;
        aZiel.WDDruckStufe := aQuelle.WDDruckStufe;
        aZiel.PBSprache := aQuelle.PBSprache;
        aZiel.ErfassKz := aQuelle.ErfassKz;
        aZiel.ProbenEingang := aQuelle.ProbenEingang;
        aZiel.VerfallDat := aQuelle.VerfallDat;
        aZiel.EingangPer := aQuelle.EingangPer;
        aZiel.Verpackung := aQuelle.Verpackung;
        aZiel.Anzahl := aQuelle.Anzahl;
        aZiel.Temperatur := aQuelle.Temperatur;
        aZiel.Sicherung := aQuelle.Sicherung;
        aZiel.Sichtpruefung := aQuelle.Sichtpruefung;
        aZiel.Produkt := aQuelle.Produkt;
        aZiel.Charge1 := aQuelle.Charge1;
        aZiel.Charge2 := aQuelle.Charge2;
        aZiel.Charge3 := aQuelle.Charge3;
        aZiel.Probenentnahme := aQuelle.Probenentnahme;
        aZiel.TerminDat := aQuelle.TerminDat;
        aZiel.TerminZeit := aQuelle.TerminZeit;
        aZiel.IntFirma := aQuelle.IntFirma;
        aZiel.IntLandKz := aQuelle.IntLandKz;
        aZiel.LagerraumKz := aQuelle.LagerraumKz;
        aZiel.HerkunftslandKz := aQuelle.HerkunftslandKz;
        aZiel.IntKopierGrund := aQuelle.IntKopierGrund;
        aZiel.Siegelnummer := aQuelle.Siegelnummer;
        aZiel.ProbLagerZeit := aQuelle.ProbLagerZeit;
        aZiel.DruckKz := aQuelle.DruckKz;
        aZiel.SPBVers := aQuelle.SPBVers;
        aZiel.SPB_Dat := aQuelle.SPB_Dat;
        aZiel.OnHold := aQuelle.OnHold;
        aZiel.Nachmuster := aQuelle.Nachmuster;
        aZiel.VersenderLandKz := aQuelle.VersenderLandKz;
        aZiel.PBSpracheEx := aQuelle.PBSpracheEx;
        aZiel.Charge3 := aQuelle.Charge3;

        Move(aQuelle.Infos, aZiel.Infos, SizeOf(aQuelle.Infos));
        Move(aQuelle.NachuntersuchTab, aZiel.NachuntersuchTab, SizeOf(aQuelle.NachuntersuchTab));
        Move(aQuelle.WennDannTab, aZiel.WennDannTab, SizeOf(aQuelle.WennDannTab));
        Move(aQuelle.PaBemerkung, aZiel.PaBemerkung, SizeOf(aQuelle.PaBemerkung));
        Move(aQuelle.Historie, aZiel.Historie, SizeOf(aQuelle.Historie));
        Move(aQuelle.SPB_PAs, aZiel.SPB_PAs, SizeOf(aQuelle.SPB_PAs));
        Move(aQuelle.SPB_Beurteilung, aZiel.SPB_Beurteilung, SizeOf(aQuelle.SPB_Beurteilung));

        for i := 1 to Length(aZiel.PruefAuftrag) do
        begin
          Move(aQuelle.PruefAuftrag[i] , aZiel.PruefAuftrag[i], SizeOf(aQuelle.PruefAuftrag[i]));
//          aZiel.PruefAuftrag[i]PruefauftragKategorie := TPruefauftragKategorie.akgStandard;
        end;
      end;
      // ---------------

  begin
  exit;
   	fs:=TFilestream.Create(NormDirVz+'SAMPLES\PROBEN.DES',fmOpenReadWrite or fmShareDenyNone);
    if fs.Size mod sizeof(ProbenType) > 0
      then
        begin
  		    fh:= FileCreate(NormDirVz+'SAMPLES\PROBEN_N.DES');
 					fileclose(fh);
 					if fh > 0
            then
  					 	begin
						   	fn:=TFilestream.Create(NormDirVz+'SAMPLES\PROBEN_N.DES',fmOpenReadWrite or fmShareDenyNone);
                fn.Size:= 0;
             		for i := 0 to (fs.Size div sizeof(pr_alt))-1 do
               		begin
 	                  fs.Position:= i * sizeof(Pr_Alt);
   		              fs.Read(pr_alt,sizeof(Pr_Alt));
                    EntschluesselnBuf(pr_alt, SizeOf(pr_alt));
                    clear(pr,SizeOf(pr));
                    Kopiere(pr_alt, pr);
                    VerschluesselnBuf(pr, SizeOf(pr));
       		          fn.Position := i * SizeOf(Pr);
           		      fn.Write(pr,Sizeof(Pr));
               		end;
			        	fn.Free;
           		end;
	      fs.Free;
		  	RenameFile(NormDirVz+'SAMPLES\PROBEN.DES', NormDirVz+'SAMPLES\ALT_PROBEN.DES');
		  	RenameFile(NormDirVz+'SAMPLES\PROBEN_N.DES', NormDirVz+'SAMPLES\PROBEN.DES');
//Nun die Dateien PROBxxxx.DES in gleicher Weise bearbeiten
	      M:=1; J:=18;                                                            //Startmonat und -jahr festlegen
  	    while j < 30 do
    	    begin
            mj:= stri(j) + Rights('00'+ stri(m),2);
          	if Fileexists(NormDirVz+'SAMPLES\PROB'+mj+'.DES') then
            	begin
					   		fs:=TFilestream.Create(NormDirVz+'SAMPLES\PROB'+mj+'.DES',fmOpenReadWrite or fmShareDenyNone);
			  		    fh:= FileCreate(NormDirVz+'SAMPLES\PROBEN_N.DES');
 								fileclose(fh);
 								if fh > 0 then
  							 	begin
								   	fn:=TFilestream.Create(NormDirVz+'SAMPLES\PROBEN_N.DES',fmOpenReadWrite or fmShareDenyNone);
                    fn.Size:= 0;
        	  	   		for i := 0 to (fs.Size div sizeof(PruefType_Alt))-1 do
          	  	   		begin
		 	                  fs.Position:= i * sizeof(Pr_Alt);
   				              fs.Read(pr_alt,sizeof(Pr_Alt));
        		            EntschluesselnBuf(pr_alt, SizeOf(pr_alt));
            		        clear(pr,SizeOf(pr));
                        Kopiere(pr_alt, pr);
        		            VerschluesselnBuf(pr, SizeOf(pr));
		       		          fn.Position := i * SizeOf(Pr);
                        fn.Write(pr,Sizeof(Pr));
                      end;
					        	fn.Free;
	           			end;
                fs.Free;
    				  	RenameFile(NormDirVz+'SAMPLES\PROB'+mj+'.DES', NormDirVz+'SAMPLES\ALT_PROB'+mj+'.DES');
    				  	RenameFile(NormDirVz+'SAMPLES\PROBEN_N.DES', NormDirVz+'SAMPLES\PROB'+mj+'.DES');
            	end;
            m:= m+ 1;
      	  	if M >12 then begin j:=j + 1; m:= 1; end;
        	end;

        	fs:=TFilestream.Create(NormDirVz+'SAMPLES\PVPROB.DES',fmOpenReadWrite or fmShareDenyNone);
          if fs.Size mod sizeof(ProbenType) > 0
            then
              begin
                fh:= FileCreate(NormDirVz+'SAMPLES\PROBEN_N.DES');
                fileclose(fh);
                if fh > 0
                  then
                    begin
                      fn:=TFilestream.Create(NormDirVz+'SAMPLES\PROBEN_N.DES',fmOpenReadWrite or fmShareDenyNone);
                      fn.Size:= 0;
                      for i := 0 to (fs.Size div sizeof(ProbenType_Alt))-1 do
                        begin
                          fs.Position:= i * sizeof(Pr_Alt);
                          fs.Read(pr_alt,sizeof(Pr_Alt));
                          EntschluesselnBuf(pr_alt, SizeOf(pr_alt));
                          clear(pr,SizeOf(pr));
                          Kopiere(pr_alt, pr);
                          VerschluesselnBuf(pr, SizeOf(pr));
                          fn.Position := i * SizeOf(Pr);
                          fn.Write(pr,Sizeof(Pr));
                        end;
                      fn.Free;
                    end;
              end;
          fs.Free;
          RenameFile(NormDirVz+'SAMPLES\PVPROB.DES', NormDirVz+'SAMPLES\ALT_PVPROB.DES');
          RenameFile(NormDirVz+'SAMPLES\PROBEN_N.DES', NormDirVz+'SAMPLES\PVPROB.DES');

      end
	else
  	fs.Free;

  end;

//MD 15.07.2013 Ende
//ES 03.03.2016 Beginn Erweiterung der Kostenstellen von 3 auf 5 mit Umspeicherung im Datensatz, nochmals 10.08.2016
procedure KostenstellenErweiternVon3auf5;
var snr,ii : integer;
    fn : string;
    fs : TFilestream;
    AnSatz : AnalyseType;
    PakSatz : PaketType;
begin
  fn:=NormDirVz+'DEFANALY.DES';
  if FileExists(fn)=false then exit;
  fs:=TFilestream.Create(fn,fmOpenReadWrite or fmShareDenyNone);
  for snr:=1 to (fs.Size div Sizeof(AnSatz))-1 do
    begin
      fs.Position:=snr*Sizeof(AnSatz);
      fs.Read(AnSatz,Sizeof(AnSatz));
      EntschluesselnBuf(AnSatz,SizeOf(AnSatz));
      Clear(AnSatz.Kostenstellen5,Sizeof(AnSatz.Kostenstellen5));
      for ii := 1 to 3 do
        begin
          AnSatz.Kostenstellen5[ii].Kostenstelle:=AnSatz.Kostenstellen_alt[ii].Kostenstelle;
          AnSatz.Kostenstellen5[ii].Anteil:=AnSatz.Kostenstellen_alt[ii].Anteil;
        end;
      VerschluesselnBuf(AnSatz,SizeOf(AnSatz));
      fs.Position:=snr*Sizeof(AnSatz);
      fs.Write(AnSatz,Sizeof(AnSatz));
    end;
  fs.Free;
  fn:=NormDirVz+'PAKET.DES';
  if FileExists(fn)=false then exit;
  fs:=TFilestream.Create(fn,fmOpenReadWrite or fmShareDenyNone);
  for snr:=1 to (fs.Size div Sizeof(PakSatz))-1 do
    begin
      fs.Position:=snr*Sizeof(PakSatz);
      fs.Read(PakSatz,Sizeof(PakSatz));
      EntschluesselnBuf(PakSatz,SizeOf(PakSatz));
      Clear(PakSatz.Kostenstellen,Sizeof(PakSatz.Kostenstellen));
      for ii := 1 to 3 do
        begin
          PakSatz.Kostenstellen[ii].Kostenstelle:=PakSatz.Kostenstellen_alt[ii].Kostenstelle;
          PakSatz.Kostenstellen[ii].Anteil:=PakSatz.Kostenstellen_alt[ii].Anteil;
        end;
      for ii:=11 to 15 do
        Clear(PakSatz.AnalyseArr15[ii],Sizeof(PakSatz.AnalyseArr15[ii]));  // erweiterte Analysengruppentabelle auf Null setzen
      VerschluesselnBuf(PakSatz,SizeOf(PakSatz));
      fs.Position:=snr*Sizeof(PakSatz);
      fs.Write(PakSatz,Sizeof(PakSatz));
    end;
  fs.Free;
end;
//ES 03.03.2016 Ende
begin
  Visible:=true;        // aber nicht sichtbar, rechts versteckt
  NetUnlock(-1,-1,-1);  // vergessene Locks erst einmal freigeben
  fTagesstatistikInDB := false;
  DataDB.MainCon.Open;
  st:=ExtractFileDir(paramstr(0));
  i:=pos(':\',st); if i>0 then delete(st,i+2,255) else st:='C:\';
  st:=st+#0;
  pc:=addr(st[1]);
  GetDiskFreeSpace(pc,w1,w2,w3,w4);    // holt die Parameter dieser Festplatte
  if 1.0*w1*w2*w3<1000000              // min. 1MB Platz sollte da sein.
    then
      begin
        WinClr(gx('53:Vorsicht, Platte fast voll!'));
        WinSet(gx('54:Achtung'));
        WinSet(sx2(gx('55:Auf der Festplatte %1 sind nur noch %2 Bytes frei.'),pc,Stri(w1*w2*w3)));
        WinSet(gx('56:Sie sollten mehr Platz schaffen, damit das Programm'));
        WinSet(gx('57:normal arbeiten kann.'));
        WinShowIcon(0,2,i);
        //if i<>0 then Application.Terminate;
      end;

  AddMenuitems;
  Delay(0);
//MD 07.05.2012 Beginn

  for I := 1 to ParamCount do
  begin
    if Paramstr(i) = '/TagesstatistikInBB' then
      fTagesstatistikInDB := true;
  end;

  if (Exp_Daten) or (FTP_Daten) //MD 03.09.2013
     or FTP_Transfer // MS 06.03.2019
     or fTagesstatistikInDB
     or IMPORT_GLIMS // MS 18.08.2019
     or LAFAKTU_BUCHUNG // MS 26.09.2022
     or fLafaktuExport // MS 08.03.2023
     or fEvalPA // MS 24.04.2023
     or fCheck_PA_Gedruckt // 01.09.2025
     or fRepair // MS 01.06.2023
     or fVisioImport // MS 05.07.2023
     or fOhneBefund // MS 03.01.2024
     or fPrognose // MS 01.02.2024
     or fWIP // MS 01.04.2025
     or INAUS_Dateien
     or XML_PBEXPORT
     or XML_PDFBATCH
     or FIXPARA_PREIS_KUNDE
     or AUTO_ACTION
     or PAKET_INIT
     or CLEAN_RESULTS
     or SENDTAGPINACHDB
     or fReorganisieren
  then begin
      Legitimation:=998;                                                        // Meine Benutzernummer für den Anfang
      found:= False;
      if FileExists(NormDirVz+'PERSON.DES')
      then
        begin
          fs:=TFilestream.Create(NormDirVz+'PERSON.DES',fmOpenRead or fmShareDenyNone);
          for snr:=1 to (fs.Size div Sizeof(Zugriff))-1 do
            begin
              fs.Position:=snr*Sizeof(Zugriff);
              fs.Read(Zugriff,Sizeof(Zugriff));
              EntschluesselnBuf(Zugriff,Sizeof(Zugriff));
              if Zugriff.Nummer=Legitimation
                then
                  begin
                    found:= True;
                    break;
                  end;
            end;
          fs.Free;
        end;
      if not found then Clear(Zugriff,Sizeof(Zugriff));
    end
  else begin
//MD 07.05.2012 Ende
      Application.CreateForm(TPasswort,Passwort);
      try
        Passwort.ShowModal;        //hier wird die Startmaske aufgebaut
        Legitimation:=Passwort.LegitimAusgabe; // als Kennung, identisch mit Zugriff.Nummer
        Zugriff:=Passwort.Zugriff;  // komplett kopieren und global im Speicher behalten
      finally
        Passwort.Free;
      end;
      Trace('User #'+stri(Legitimation) + ' ' + ZugriffKomplettName);

      if prpDevMode
      and (Zugriff.Nummer <= 0 )
      and (Legitimation <> -2) // Nicht Abbrechen geklickt
      then begin
        Zugriff.Nummer := 995;
        Legitimation := Zugriff.Nummer;
      end;

      mnDBAuswahl.Enabled := CheckZugriff(281);

      if(Zugriff.Nummer > 0)
      then begin
//        gTcpClientManager:= TTcpClientManager.Create(Handle);
//        gTcpClientManager.Anmelden(Zugriff.Nummer,
//                                   Strip(Zugriff.Vorname),
//                                   Strip(Zugriff.Nachname),
//                                   pcnr);

        if (Trim(Calls.ZugriffKomplettName) <> '')
        and (not SameText(WFix.UserName,StrLeft(Calls.ZugriffKomplettName,SizeOf(WFix.UserName)))) then
        begin
          SetStr(StrLeft(Calls.ZugriffKomplettName,SizeOf(WFix.UserName)),WFix.UserName,SizeOf(WFix.UserName));
          SaveWFix;
        end;

        TMitarbeiterOrdnerData.StaticInitMitarbeiterOrdner(Zugriff.Nummer,
                                                           Strip(Zugriff.Email));
        TMitarbeiterOrdnerData.StaticSucheOrdner(Zugriff.Nummer,
                                                 TOrdnerTyp.otPruefbericht,
                                                 mPbOutOrdner);
        mPbOutOrdner := ExpandUNCFileName(Trim(mPbOutOrdner));
        fPbVersandManager.OutOrdner := mPbOutOrdner;
        // Thread-Init
        //fPbEmailVersand := TPbEmailVersand.Create(CurrentConString);
        // Thread-Init
        fPbVersandOrdner := TPbVersandOrdner.Create(mPbOutOrdner,
                                                    TPbVersandManager.StaticGetLocalOUT,
                                                    Zugriff.Nummer,
                                                    fPbVersandManager );
        tmPbVersandOrdner.Interval := TKonfig.StaticHoleArchivOrdnerIntervall();
        tmPbVersandOrdner.Enabled := (Trim(mPbOutOrdner) <> '');

//        fAutoActionThread := TAutoActionThread.Create(Zugriff.Nummer);

        if not Assigned(fEvalDB)
        then fEvalDB := TEvalDB.CreateEvalDB(cOnEvalDB_Info,
                                             Application.MainFormHandle,
                                             prpDevMode,
                                             Trim(Trim(Zugriff.Vorname) + ' ' + Trim(Zugriff.Nachname)),
                                             Zugriff.Nummer,
                                             mPbOutOrdner
                                             );

        if not Assigned(fPA_Thread)
        then fPA_Thread := TPA_Thread.Create(Zugriff.Nummer);

        if not Assigned(fPA_DelThread)
        then fPA_DelThread:= TPA_DelThread.Create();

        if not Assigned(fProbeDelThread)
        then fProbeDelThread:= TProbeDelThread.Create();
      end;//if
    end;
  fFlushAll;
  Delay(0);
  if Legitimation=-2  // auf Abbrechen gedrückt
    then
      begin
        StopPcnr;
        //ZurInfo('Abbrechen gedrückt');
        Application.Terminate;
        exit;
      end;
  if Legitimation=0
    then
      begin
        StopPcnr;
        WinClr(gx('58:Ungültiges Kennwort'));
        WinSet(gx('59:Sie haben kein gültiges Kennwort eingegeben.'));
        WinSet(gx('60:Das Programm wird beendet.'));
        WinShowIcon(0,2,i);
        Application.Terminate;
        exit;
      end;
  //trace('LaDIS Legitimation'+Stri(Legitimation));
  //if Legitimation=-1 then Legitimation:=9;   // vorläufig, bis alle routinen fertig
  //XF 07.04.2015 Beginn
  if (not Exp_Daten) and (not FTP_Daten) and (not FTP_Transfer) and (not INAUS_Dateien) and
     (not XML_PBEXPORT) and (not XML_PDFBATCH) and (not SENDTAGPINACHDB)
     and (not IMPORT_GLIMS) and (not LAFAKTU_BUCHUNG) and not fTagesstatistikInDB and not fLafaktuExport
     and not fEvalPA and not fRepair and not fVisioImport and not fOhneBefund and not fPrognose
     or not fWIP or not fCheck_PA_Gedruckt or not fReorganisieren then
  begin
    if (Legitimation=-1) and (Passwort.Zugriff.Nummer=0) then
    begin
      StopPcnr;
      //WinClr('INFO Legitimation...');
      //WinSet('Legitimation:'+Stri(Legitimation));
      //WinSet('LegitimAusgabe:'+Stri(Passwort.LegitimAusgabe));
      //WinSet('Zugriff:'+Stri(Passwort.Zugriff.Nummer));
      //WinSet('Kennwort:'+Passwort.Zugriff.Kennwort);
      WinClr(gx('58:Ungültiges Kennwort'));
      WinSet(gx('59:Sie haben kein gültiges Kennwort eingegeben.'));
      WinSet(gx('60:Das Programm wird beendet.'));
      WinShowIcon(0,2,i);
      Application.Terminate;
      exit;
    end;
  end;

  //XF 07.04.2015 Ende
  Menu.Items.Enabled:=false;
  ProgrammiererHilfsroutinen1.Visible:= CheckZugriff(199);   //MD 27.09.2011

  //Ueberschrift:=Strip(ConvertDosToWin(LizLizenzName));
  //Ueberschrift:='Applica GmbH · Olof-Palme-Str. 8 · 28719 Bremen'; // kurzzeitig 26.05.07
  //Ueberschrift:='Intertek Food Services GmbH';

  Visible:=false;
  Delay(0);
  MustReorg:=false;
  Application.OnHint:=DoShowHint;
  Fix.Load;
  if Fix.Fixdata.DatenVersionNr=0
    then
      with Fix.FixData do
        begin
          LetztesPrgDat:=0;      // nachträglich änderbar an 1. Stelle in Fixdaten
          DatenVersionNr:=1;     // zunächst festlegen, später frei verfügbar
        end;
  //Fix.FixData.LetztesPrgDat:=DatumVali('25.03.2012'); // test
  if Fix.FixData.LetztesPrgDat<=DatumVali('01.06.2011') // 06.06.2011 Probleme mit defekter Fixdaten.des
    then
      begin
        WinClr('Datenfehler / Data error');
        WinSet('Die Datei FIXDATEN.DES ist defekt!');
        WinSet('Der Datenfehler muss repariert werden.');
        WinShowIcon(0,2,control);
        Close;
        exit;
      end;
//  if DatumVali(ErstellDatum)<Fix.FixData.LetztesPrgDat
//    then
//      begin
//        WinClr(gx('61:Programm zu alt!'));
//        WinSet(gx('62:Achtung!'));
//        WinSet(gx('63:Sie haben Ihr Programm mit einer älteren Version überschrieben!'));
//        WinSet(gx('64:Kopieren Sie das letzte Update vom ')+DatumStri(Fix.FixData.LetztesPrgDat)+gx('65: oder eine'));
//        WinSet(gx('66:neuere Version wieder ein und starten das Programm dann erneut.'));
//        WinSet(gx('67:Auf anderem Wege lässt sich das Programm nicht ausführen.'));
//        WinShowIcon(0,2,control);
//        Close;
//        exit;
//      end;
  if DatumVali(ErstellDatum)>Fix.FixData.LetztesPrgDat
    then
      begin
        {if Fix.FixData.LetztesPrgDat<DatumGeti(15,11,2007)
          then AnalyseUmsetzen151107;  // Probenmenge=20g und Preisliste=ABCD {}
        {if Fix.FixData.LetztesPrgDat<DatumGeti(19,02,2008)
          then AnalyseUmsetzen190208;  // Wertedatei auf 1 setzen bei Schwermetallen {}
        //if Fix.FixData.LetztesPrgDat<DatumGeti(03,11,2010)
        //  then Clear(Fix.FixData.FormularVerwaltung,Sizeof(Fix.FixData.FormularVerwaltung));
        //if Fix.FixData.LetztesPrgDat<DatumGeti(06,12,2010)
        //  then DatenVerschluesseln;
        //if Fix.FixData.LetztesPrgDat<DatumGeti(11,01,2011)
        //  then DatumUmsetzen;
        //if Fix.FixData.LetztesPrgDat<DatumGeti(17,02,2011)
        //  then ProbendateiLoeschen; // es wird in Zukunft ein Unterverzeichnis verwendet
        //if Fix.FixData.LetztesPrgDat<DatumGeti(19,04,2012)
         //then Tabellenlängenänderung;
        //if Fix.FixData.LetztesPrgDat<DatumGeti(16,07,2013)                      //MD 15.07.2013
           //then ProbenTabellenlängenänderung;                                   //MD 15.07.2013
        if Fix.FixData.LetztesPrgDat<DatumGeti(10,08,2016)                      //ES 03.03.2016 und 08.10.2016 neuer Versuch
          then KostenstellenErweiternVon3auf5;

        sonstig.VerschluesselFlag:=true;
        Clear(Fix.FixData.Ueberschrift,Sizeof(Fix.FixData.Ueberschrift));
        Fix.FixData.LetztesPrgDat:=DatumVali(ErstellDatum);
        Fix.Save;
        MustReorg:=true;
      end;

  if Fix.FixData.Technisch then StatusZeile.Panels[0].Text:='PC '+Stri(PCnr); //##
  WFix.Gestartet:=true;
  Main.Color:=Label1.Color;
  with Fix.FixData do
    begin
      Clear(Reserve2,Sizeof(Reserve2));
      Clear(Reserve3,Sizeof(Reserve3));
      Clear(Reserve4,Sizeof(Reserve4));
      Clear(Reserve,Sizeof(Reserve));
    end;

  SetScreenPosition(self,WFix.MainKoord,0);
  Delay(0);
//  ProbenTabellenlängenänderung01;

  if OpenFiles=false      // alle wichtigen Dateien für schnellen Zugriff öffnen
    then MustReorg:=true;
  if MustReorg
    then HilfReorganisierenClick(nil);

  // MS 15.03.2018 Beginn
  // MS 21.03.2018: Ist einmal zur Initialisierung durchgelaufen
  //patchSpracheZuSprachePB;
  // MS 15.03.2018 Ende
  // MS 21.03.2018 Beginn
//  setzeStandardTextVerwenden;
  // MS 21.03.2018 Ende
  // MS 20.08.2018 Beginn
//  checkPollenanalyse;
  // MS 20.08.2018 Ende
  // MS 22.08.2018 Beginn
//  KundenRechnungUSD;
  // MS 22.08.2018 Ende
  // MS 25.02.2019 Beginn
//  patchKundeXML_PB;
  // MS 25.02.2019 Ende
//   InitKundeHeristo;
     // MS 12.03.2020
//     InitKundeExportToExcel;

  if fTagesstatistikInDB then
  begin
    StatistikderProben1.Click;
    Close;
    exit;
  end;

  // MS 27.05.20206
  if fReorganisieren
  then begin
    SilentReorganisation;
    Close;
    exit;
  end;

  // nun fertig aufgebaut für Anzeige
//MD 07.05.2012 Beginn
  if Exp_Daten
    then
      begin
      {
      --> Kein EXPORT nach alte CSV, weil es dauert zu viel!!!!
//        EXPORT_SQLSRV := false;                                               // XF 23.11.2016
//        AllesExportieren;                                                     // XF 23.11.2016
      }
        //
        EXPORT_SQLSRV := true;
        AllesExportieren;
//        StopPcnr;
        close;
        Application.Terminate;
        exit;
      end;
//MD 07.05.2012 Ende
//MD 03.09.2013 Beginn
  if FTP_Daten
    then
      begin
        FTP_Hochladen;
        close;
        Application.Terminate;
        exit;
      end;
//MD 03.09.2013 Ende

  // MS 06.03.2019 Start
  if FTP_Transfer then
  begin
    TFTP_Data.Execute;
    Close;
    Application.Terminate;
    exit;
  end;
  // MS 06.03.2019 Ende

//
//XF 17.12.2014 Beginn
  if INAUS_Dateien then begin
    trace('LaDIS Start - PIInAusLabImport');
    Zugriff.Nummer := -1;
    PIInAusLabImport1Click(nil);
    trace('LaDIS Ende - PIInAusLabImport');
    close;
    Application.Terminate;
    exit;
  end;
//XF 17.12.2014 Ende
//
//XF 19.01.2016
  if XML_PBEXPORT then begin
    trace('LaDIS Start - XML_PBEXPORT');
    XML_Herstellen;
    trace('LaDIS Ende - XML_PBEXPORT');
    close;
    Application.Terminate;
    exit;
  end;
//XF 19.01.2016

//XF 19.01.2016
  if XML_PDFBATCH then begin
    trace('LaDIS Start - XML_PDFBATCH');
    PDF_Batch_Herstellen;
    trace('LaDIS Ende - XML_PDFBATCH');
    close;
    Application.Terminate;
    exit;
  end;
//XF 19.01.2016

//XF 18.11.2019
  if SENDTAGPINACHDB then begin
    trace('LaDIS Start - Neue PIs nach DB');
    TagPIs_NachDB;
    trace('LaDIS Ende - Neue PIs nach DB');
    close;
    Application.Terminate;
    exit;
  end;
//XF 18.11.2019

  // MS 11.08.2020 Start
//  if PAKET_INIT then
//  begin
//    Calls.SetzeGenehmigt();
//    Close;
//    Application.Terminate;
//    exit;
//  end;
  // MS 11.08.2020 Ende

  if CLEAN_RESULTS
  then begin
    Calls.LoescheUngueltigeErgebnisDaten();
    Close;
    Application.Terminate;
    exit;
  end;//if

  if fLafaktuExport then
  begin
    TLafaktuManager.StaticDoAutoExport();
    Close;
    Application.Terminate;
    exit;
  end;  //if

  if fEvalPA then
  begin
//    trace('Start -> TProbeManager.StaticCheckSafePA');
//    TProbeManager.StaticCheckSafePA;
//    trace('Ende -> TProbeManager.StaticCheckSafePA');

//    trace('Start -> TPerformanceInfoData.StaticDoEvalPA');
    TPerformanceInfoData.StaticDoEvalPA(DataDB.MainCon);
//    trace('Ende -> TPerformanceInfoData.StaticDoEvalPA');

//    trace('Start -> TProbeManager.StaticDoProbenAnalysePA_Nachtragen');
    TProbeManager.StaticDoProbenAnalysePA_Nachtragen;
//    trace('Ende -> TProbeManager.StaticDoProbenAnalysePA_Nachtragen');

    Close;
    Application.Terminate;
    exit;
  end;  //if

  if fCheck_PA_Gedruckt
  then begin
    TProbeManager.StaticCheckPA_Gedruckt;
    Close;
    Application.Terminate;
    exit;
  end;

  if IMPORT_GLIMS then
  begin
    { TODO : IMPORT_GLIMS }
    TGlimsAktion.StaticImport(DataDB.MainCon);
    Close;
    Application.Terminate;
    exit;
  end;  //if

  if fRepair then
  begin
    TProbeManager.StaticCheckProbeEx;
//    TProbeManager.StaticCheckLadisProben;
    TProbeManager.StaticPIexistsLadis;
    TProbeManager.StaticProbenAnalyseExistsLadis;
//    TProbeManager.StaticDoRepair();
    Close;
    Application.Terminate;
    exit;
  end;  //if

  if fVisioImport then
  begin
    TVisioManager.StaticImportVisio();
    Close;
    Application.Terminate;
    exit;
  end;  //if

  if fOhneBefund
  then begin
    TPruefEinzel.StaticLaborManagerDoOhneBefund(self.CurrentConString,
                                                TPruefEinzel.StaticDoOhneBefund // Reference-Procedure
                                                );
    Close;
    Application.Terminate;
    exit;
  end;  //if

  if fPrognose
  then begin
    TPrognose.StaticDoPrognoseAktuellerMonat(true);// true ->  Mit Prognose-Protokoll
    Close;
    Application.Terminate;
    exit;
  end;  //if

  if fWip
  then begin
    TWIP_Manager.StaticDoWorkInProgress();
    Close;
    Application.Terminate;
    exit;
  end;  //if

  if LAFAKTU_BUCHUNG then
  begin
    TLafaktuManager.StaticAuswertWirtschaftsprueferDB(true, // AUTO-RUN
                                                      IncludeTrailingPathDelimiter(NormDirVz)+'Reporting\FiBu Übergabe\2015\'
                                                     );
    Close;
    Application.Terminate;
    exit;
  end;  //if

  if FIXPARA_PREIS_KUNDE then
  begin
//    TFixParaManager.StaticInitPreis2;
    TAnalysenManager.StaticInitWirkstoffPflicht;
//    TPaketManager.StaticInitPreisKat4;
//    InitKundeFixParaPreis();
    Close;
    Application.Terminate;
    exit;
  end;

  if AUTO_ACTION then
  begin
    TAutoActionManager.StaticExecute();
    Close;
    Application.Terminate;
    exit;
  end;


  AktStat(gx('68:Haupt - Funktionswahl'));
  StatusZeile.Panels[2].Text:=gx('69:Leg.')+Stri(Zugriff.Nummer)+' '+Strip(Zugriff.Kuerzel);
  ActiveControl:=EndButton;

//  fLogUserData.SyncLogs();
//  // Pruefen, ob Ladis auf anderen Computern mit der LadisPc-Nr. laeuft.
//  if not LogUserData.PruefMehrfachAnmeldung(HoleLadisPcNr(),SysInfo.ComputerName)then
//  begin
//    StopPcnr;
//    Application.Terminate;
//    exit;
//  end;
//

  try
    if(Trim(SysInfo.Computername) <> '')
    then begin
//      fLogUserData.LoeschePcName(SysInfo.Computername);
      fLogUserData.LogUser(Zugriff.Nummer,
                           HoleLadisPcNr(),
                           SysInfo.Computername,
                           Zugriff.Nachname,
                           Zugriff.Vorname,
                           IP_Adress);
    end;//if
  except
    on E : Exception do
      AppException(nil,E);
  end;
end;

procedure TMain.FormClose(Sender: TObject; var Action: TCloseAction);
var i,z,control : integer;
    StartInfo : TStartAnzeige;
    procedure PrintFilesLoeschen;  {##}
    var st : string;
        sr : TSearchRec;
    begin
      st:=NormDirVz+'NETSUB\';
      if FileExists(st+'NETPCVZ.NES')=false then st:='';
      if FindFirst(st+'PRINT'+Stri(PcNr)+'.*',faArchive,sr)=0
        then
          repeat
            try
              DeleteFile(st+sr.Name);
            except
              // löschen nicht möglich, Datei im Zugriff
            end;
          until FindNext(sr)<>0;
      FindClose(sr);
    end;                           {##}
begin
  Merke;
  Action:=caHide;
  z:=0;
  for i:=1 to 100
  do begin
    try
      if (JobList[i].Active>0)
      and (JobList[i].ReadWriteMode=0)   // reine Anzeige-Fenster schließen
      and (Assigned(JobList[i].Close))
      then JobList[i].Close;
    except
      Continue;
    end;
  end; //for

  WinClr(gx('70:Anwendung schließen'));
  WinSet(gx('71:Folgende Programmzweige sind noch aktiv:'));
  for i:=1 to 100 do                         // nur dann verlassen, wenn alle
    if (JobList[i].Active>0)                      // Unterprogramme beendet sind
    and (Assigned(JobList[i].Close))
    then begin
      z:=z+1;
      WinSet(' - '+JobList[i].Name);
      //trace('Schließen nicht möglich: Job '+stri(i)+' ist noch aktiv');
    end;

  //XF 08.05.2015
  //if z>0
  if (z>0) and (not STOP_BEFEHL)
    then
      begin
        EndButton.Enabled:=true;
        if z=1
          then
            begin
              WinSet(gx('72:Dieses Fenster muss zuvor geschlossen werden.'));
              WinSet(gx('73:Möchten Sie dieses Fenster automatisch schließen lassen ?'));
            end
          else
            begin
              WinSet(gx('74:Diese Fenster müssen zuvor geschlossen werden.'));
              WinSet(sx1(gx('75:Sollen alle %1 Fenster nun automatisch geschlossen werden,'),Stri(z)));
              WinSet(gx('76:auch auf die Gefahr hin, eventuell Daten zu verlieren ?'));
            end;
        WinShowIcon(3,5,control);
        if control=0
          then
            begin
              for i:=1 to 100 do
                if JobList[i].Active>0 then JobList[i].Close;
              z:=0;
            end;
      end;
  //XF 08.05.2015
  //if z=0
  try
    if (z=0) or (STOP_BEFEHL)
      then
        begin                     // Beenden des Programms mit komplettem Abschluß
          try        //XF
            Cursor:=crHourGlass;
            Application.CreateForm(TStartAnzeige,StartInfo);
            StartInfo.Label2.Caption:=gx('77:Datenbank wird geschlossen...');
            StartInfo.Show;
            Application.ProcessMessages;
            NetUnlock(-1,-1,-1);
            JobList[0].Active:=0;
            Application.OnHint:=nil;
            Fix.Load;
            for i:=1 to 10 do
              Fix.Fixdata.Statistik[i]:=Fix.Fixdata.Statistik[i]+FStatistik[i];
            Fix.Save;
            //if Assigned(Hintergrund) then Hintergrund.Close;
            //FreeAndNil(Hintergrund);
            PrintFilesLoeschen;  // neu ab 2.9.04
            CloseFiles;     // Gegenstück zu openfiles
            fUnAssignAll;   // alle restlichen Dateien schließen
            StopPCnr;       // auf jeden Fall den aktuellen PC aus der Liste austragen

            {if Assigned(KommProt)
              then
                begin
                  KommProt.SaveToFile(NetDirVz+'Komm'+Stri(PcNr)+'.txt');  //## merken
                  KommProt.Free;
                end;}
            StartInfo.Free;
            Cursor:=crDefault;
            Action:=caFree;
          except      //XF
            exit;     //XF
          end;        //XF
        end
      else
        begin
          Action:=caNone;
          for i:=1 to 100 do
            if JobList[i].Active>0 then JobList[i].Focus;
        end;
  finally
    fPbVersandManager.DurchsuchenAbbrechen(nil);
    fLogUserData.UnlogUser();

    Sleep(100);

    if Assigned(fPbVersandOrdner)
    then ThreadBeenden(fPbVersandOrdner);

    if Assigned(fPbEmailVersand)
    then ThreadBeenden(fPbEmailVersand);

    if Assigned(fEvalDB)
    then ThreadBeenden(fEvalDB);

    if Assigned(fPbVersandManager)
    then FreeAndNil(fPbVersandManager);

    if Assigned(fAutoActionThread)
    then ThreadBeenden(fAutoActionThread);

    if Assigned(fPA_Thread)
    then ThreadBeenden(fPA_Thread);

    if Assigned(fPA_DelThread)
    then ThreadBeenden(fPA_DelThread);

    if Assigned(fProbeDelThread)
    then ThreadBeenden(fProbeDelThread);
  end;//finally

  // Timer, in dem der Thread "fPbVersandOrdner" gestartet wird, auf jeden Fall abschalten.
  tmPbVersandOrdner.Enabled := false;
  // Bei Beenden des Threads in "OnDestroy" haengt sich das Programm auf!?
  // Abbruch -> PB-Ordner-Durchsuchen
end;

procedure TMain.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  CanClose := true;

  if Assigned(fPbEmailVersand)
  and (fPbEmailVersand.MailList.Count > 0)
  then begin
    fPbEmailVersand.CloseLadis := true;
    LadisMessage(['Es gibt offenbar noch offene Emails für Prüfberichte!',
                  'Diese müssen Sie entweder versenden oder verwerfen!',
                  '',
                  'Ladis wird nach Abschluss des letzten',
                  'Vorgangs automatisch geschlossen.']
                  );
    // Evtl. ist an dieser Stellen der Thread für den PB-Versand schon fertig.
    // Daher nochmal prüfen.
    CanClose := (fPbEmailVersand.MailList.Count = 0);
  end;//if
end;

procedure TMain.ThreadBeenden(aThread : TBasisThread);
begin
  FreeAndNil(aThread);
end;


procedure TMain.FormDestroy(Sender: TObject);
var i : integer;
    sh : string;
    pc1 : string;
    lpStartUp : TStartupInfo;
    lpProcessInformation: TProcessInformation;
    function ProcessUpdate(fn,fneu : shortstring; Batch:boolean) : boolean;
        var i,j,control,mx,sn,fsx : integer;
            k,ii,chk,cpos : integer;
            fs : TFilestream;
            NeuSubNr,AltSubNr : integer;
            Edat : char10;
            EVers : char4;
            mTmpLizPrgNummer: string;
            Eintrag : record
                          LizVorabPruefsumme : integer;
                          LizPrgNummer   : char8;
                          LizLizenzName  : char48;
                          LizUmfang      : integer;
                          LizVirCheckLen : char4;
                          LizVirCheckSum : char4;
                          LizNachCheckWert : integer;
                      end;
            buf : array [0..$ffff] of byte;  // gerade Anzahl Bytes notwendig
        begin
          Blank(Edat,Sizeof(Edat));
          Blank(EVers,Sizeof(EVers));
          fs:=TFilestream.Create(fn,fmOpenReadWrite or fmShareDenyNone);
          fsx:=fs.Size;
          sn:=0;
          if fsx>=1000000  // Programm ist mindestens 1 MB groß
          then  // nur falls komplettes Programm möglich
          repeat
            mx:=SizeOf(buf);
            if mx>fsx-sn then mx:=fsx-sn;
            fs.Position:=sn;
            fs.Read(buf,mx);
            for i:=0 to mx-90 do
              if buf[i]=$aa         // Anfangsstelle gefunden ?
               then
                if buf[i+1]=$55
                then
                if (buf[i+2]=0) and (buf[i+3]=0) and (buf[i+72]=$44) and
                   (buf[i+73]=$88) and (buf[i+74]=$22) and (buf[i+75]=$11)
                then    // alle Rahmenbytes müssen stimmen
                  begin
                    sn:=sn+i;  // sn zeigt auf Anfang des Einstellungsbereiches
                    mx:=91;
                    fs.Position:=sn;
                    fs.Read(buf,mx);
                    j:=4;
                    Move(buf[Sizeof(Eintrag)  ],EVers,Sizeof(EVers));
                    Move(buf[Sizeof(Eintrag)+5],Edat,Sizeof(Edat));
                    NeuSubNr:=Vali(Copy(EVers,3,2));
                    AltSubNr:=Vali(Copy(LizVersion,3,2));
                    mTmpLizPrgNummer := LizPrgNummer;
                    if StrCmp(mTmpLizPrgNummer,buf[j],Sizeof(mTmpLizPrgNummer))<>0
                     then   // nicht Ausliefernr, sondern muss einstellen
                     begin
                      if (Copy(EVers,1,2)=Copy(LizVersion,1,2)) and
                         ((NeuSubNr=AltSubNr+1) or (NeuSubNr=AltSubNr))
                       then
                        begin
                          Eintrag.LizVorabPruefsumme:=LizVorabPruefsumme;
                          Eintrag.LizPrgNummer:=LizPrgNummer;
                          Eintrag.LizLizenzName:=LizLizenzName;
                          //SetStr('Applica GmbH · Olof-Palme-Str. 8 · 28719 Bremen',Eintrag.LizLizenzName,Sizeof(Eintrag.LizLizenzName));

                          //SetStr('Intertek Food Services GmbH, Bremen',Eintrag.LizLizenzName,Sizeof(Eintrag.LizLizenzName));

                          Eintrag.LizUmfang:=LizUmfang;
                          Move(fsx,Eintrag.LizVirCheckLen,4); // Dateilänge vermerken
                          Eintrag.LizVirCheckSum:=#0#0#0#0;
                          Eintrag.LizNachCheckWert:=LizNachCheckWert;

                          fs.Position:=sn;
                          fs.Write(Eintrag,Sizeof(Eintrag));  // Umfang usw. geschrieben.
                          FlushFileBuffers(fs.Handle);
                          Chk:=0;
                          CPos:=0;
                          repeat
                            k:=SizeOf(buf);
                            if k>fsx-cpos then k:=fsx-cpos;
                            fs.Position:=cpos;
                            fs.Read(buf,k);
                            for ii:=0 to k-1 do
                              begin
                                chk:=chk+buf[ii];
                                if odd(ii) then chk:=chk+buf[ii]; // Reihenfolge-abhängig
                              end;
                            cpos:=cpos+k;
                          until cpos>=fsx;
                          fs.Position:=sn;
                          fs.Read(Eintrag,Sizeof(Eintrag));
                          Move(chk,Eintrag.LizVirCheckSum,4);       // Virus-Checksum vermerken
                          fs.Position:=sn;
                          fs.Write(Eintrag,Sizeof(Eintrag)); // Virus-Checksum geschrieben.
                          FlushFileBuffers(fs.Handle);
                        end
                       else
                        begin
                          WinClr(gx('78:Falsche Programmversion'));
                          WinSet(sx1(gx('79:Sie haben eine Programmversion %1 zum Einspielen vorbereitet,'),EVers));
                          WinSet(sx1(gx('80:obwohl Sie die Version %1 benutzen.'),LizVersion));
                          WinSet(gx('81:Sie können immer nur die nächsthöhere Version einspielen, falls Sie'));
                          WinSet(gx('82:nicht "Ihre individuelle Programmversion" zugestellt bekommen.'));
                          WinSet(gx('83:Updates aus dem Internet oder von einer Verteiler-CD müssen'));
                          WinSet(gx('84:lückenlos und immer aufsteigend eingelesen werden.'));
                          WinSet('');
                          WinSet(gx('85:Soll die Update-Datei wieder gelöscht werden ?'));
                          WinShowIcon(1,5,control);
                          fs.Free;
                          if control=0
                            then DeleteFile(fn);
                          Result:=false;
                          exit;
                        end;
                     end;
                    fs.Free;
                    {urInfo('nun umbenennen');
                    if RenameFile('winlohn.exe','winlohn.old')
                      then            zurInfo('fertig umbenannt')
                      else zurinfo('kann nicht umbenannt werden');}

                    if DatumVali(Edat)<DatumVali(ErstellDatum)
                      then
                        begin
                          WinClr(gx('86:Ältere Version gefunden!'));
                          WinSet(sx1(gx('87:In Ihrem Verzeichnis befindet sich eine Update-Version vom %1,'),Edat));
                          WinSet(sx1(gx('88:Sie arbeiten jedoch bereits mit der Version vom %1.'),ErstellDatum));
                          WinSet(gx('89:Die Update-Datei kann nicht eingespielt werden, da das Programm'));
                          WinSet(gx('90:dann nicht mehr fehlerfrei laufen würde.'));
                          WinSet(gx('91:Soll die Update-Datei wieder gelöscht werden ?'));
                          WinShowIcon(1,5,control);
                          if control=0
                            then DeleteFile(fn);
                          Result:=false;
                        end
                      else
                        begin
                          Result:=true;
                        end;
                    exit;                     // fertig, Aussprung
                  end;
            sn:=sn+mx-90;
          until (sn>=fs.Size) or (mx<=80);
          fs.Free;
          Result:=false;
        end;
begin  // beim Abschluss dieser Hauptmaske sind bereits alle anderen Komponenten
       // freigegeben und zerstört
       // nur noch "lokale" Funktionen stehen zur Verfügung, um Update zu erkennen

//  fLogUserData.LoeschePcName(SysInfo.Computername);

  sh:=ExcludeTrailingBackslash(ExtractFilePath(ParamStr(0)));
  ChDir(sh);
  if FileExists('ISEBManu.bat')  //## irgendwelche Fernsteuer-Befehle ausführen
    then
      begin
        pc1:=Uppercase('ISEBMANU.bat');     //##
        Clear(lpStartUp,SizeOf(lpStartUp));
        lpStartUp.cb:=SizeOf(lpStartUp);
        lpStartUp.wShowWindow:=sw_ShowNormal;
        CreateProcess(nil,PChar(pc1),
                      nil,nil,false,CREATE_NEW_PROCESS_GROUP,nil,nil,
                      lpStartUp,lpProcessInformation);
        //WinExec(pc1,sw_showNormal);   // zwar alte Funktion, funktioniert aber
      end;
  if FileExists('LADIS.CPR')    //## als komprimierte .exe, auspacken
    then UnpackCprFile('LADIS.CPR','LADIS.UPD');  //## zunächst auspacken
  if FileExists('LADIS.UPD')    //## als exe, aber ohne Umfang
    then
     if CheckZugriff(86)  // Update einspielen erlaubt
      then
      if ProcessUpdate('LADIS.UPD','LaDIS.exe',false)  //##
        then
          begin
            WinClr(gx('92:Update wird eingespielt'));
            WinSet(gx('93:Die Update-Version, die sich auf der Festplatte befindet,'));
            WinSet(gx('94:kann nun eingespielt werden. '));
            WinSet(gx('95:Dieses funktioniert jedoch nur dann, wenn kein anderer PC im Netzwerk'));
            WinSet(gx('96:mehr mit diesem Programm arbeitet. Alle anderen Stationen müssen das'));
            WinSet(gx('97:Programm deshalb kurzfristig verlassen.'));
            WinSet(gx('98:Sind Sie sicher, dass kein anderer Benutzer mehr in diesem Programm arbeitet ?'));
            WinShowIcon(3,3,i);
            if i=0
              then
                begin // neu: Abbruch vorher möglich, nur bei echter Bestätigung mit OK einspielen
                  CopyFile(PChar(AnsiString('LADIS.EXE')),           //##
                           PChar(AnsiString('UPDATE.EXE')),false);   //## legt Kopie an

                  pc1:=Uppercase('UPDATE.EXE DO_COPY LADIS.UPD LaDIS.EXE'); //## führt copy aus
                  Clear(lpStartUp,SizeOf(lpStartUp));
                  Clear(lpProcessInformation,SizeOf(lpProcessInformation));
                  lpStartUp.cb:=SizeOf(lpStartUp);
                  lpStartUp.wShowWindow:=sw_ShowNormal;
                  CreateProcess(nil,PChar(pc1),
                          nil,nil,false,CREATE_NEW_PROCESS_GROUP,nil,nil,
                          lpStartUp,lpProcessInformation);
                end;
            exit;  // erledigt mit eigenem Programm
           //WinExec(pc1,sw_showNormal); // zwar alte Funktion, funktioniert aber
          end;

//  if Assigned(gTcpClientManager)
//  then begin
//    gTcpClientManager.StopLifeSign;
//    if (Zugriff.Nummer > 0)
//    then gTcpClientManager.Abmelden(Zugriff.Nummer,
//                                    Strip(Zugriff.Vorname),
//                                    Strip(Zugriff.Nachname),
//                                    pcnr);
//    gTcpClientManager.Free;
//  end;//if

  Dispose(SprachenArray);
  fInfoTextListe.Free;
  JclRemoveExceptNotifier(LogException);
  FExcLog.Free;
end;

procedure TMain.PrgBeenden(Sender: TObject);
begin
  EndButton.Enabled:=false;
  Close;
end;

procedure TMain.DoShowHint(Sender: TObject);
begin
  StatusZeile.Panels[1].Text:=Application.Hint;
end;

procedure TMain.PrgInfoMenuClick(Sender: TObject);
begin
  Application.HelpCommand(15,0);  // ruft immer den Hilfe-Inhalt als Buch auf
  //Application.HelpCommand(Help_Contents,0);
end;

procedure TMain.FoodLimsImport1Click(Sender: TObject);
begin
  TGlimsImportForm.StaticShow(Application) ;
end;

procedure TMain.FormActivate(Sender: TObject);
begin
  if VorzeitigerAbbruch then exit;
  Application.OnHint:=DoShowHint;
  ShowHint:=true;
  AktStat(gx('99:Haupt - Funktionswahl'));
  SetFocus;
  if EndButton.CanFocus
    then ActiveControl:=EndButton
    else ActiveControl:=nil;
end;

procedure TMain.HilfSystemClick(Sender: TObject);
  var Prg : TSystemEinstellung;
begin
  if CheckZugriffT(84)=false then exit;
  Application.CreateForm(TSystemEinstellung,Prg);
  Prg.Run;
end;

procedure TMain.HilfReorganisierenClick(Sender: TObject);
var JaNein : string;
begin
  if not CheckUniqueUser then
    exit;

  //XF 24.09.2014 Beginn ---> Sicherheitsfrage, um falsche Auswahl zu vermeiden
  JaNein:=InputBox('Sicherheitsfrage. Antwort: Ja oder Nein','Sind Sie sicher, alle Dateien zu reorganisieren?','Nein');
  JaNein:=Strip(JaNein);
  if (JaNein<>'Ja') and (JaNein<>'ja') then exit;
  //XF 24.09.2014 Ende
  StatusZeile.Panels[1].Text:=gx('101:Es wird reorganisiert...');
  Reorganisieren(gProgrammStartZeitpunkt,
                 Sender<>nil,
                 Sender=ReorganisierenMitCheck,
                 False,
                 nil // TMessageReceiverPrc
                 );
  StatusZeile.Panels[1].Text:='';
end;

procedure TMain.InfoClick(Sender: TObject);
var i,control,ver : integer;
    st : string;
begin
  WinClr(gx('102:Infos zum Programm und PC'));
  WinSet(sx1(gx('103:Dieses Programm heißt    %1'),ExtractFileName(paramstr(0))));
  WinSet(sx1(gx('104:und läuft im Verzeichnis   %1'),ExtractFilePath(paramstr(0))));
  WinSet(sx1(gx('105:auf dem PC  "%1"'),SysInfo.Computername));
  WinSet(sx1(gx('106:als PC-Nr.  %1.'),Stri(PCnr)));
  WinSet(sx1(gx('107:Das Programm wurde erstellt am %1'),ErstellDatum));
  WinSet(sx2(gx('108:und hat die Programm-Nummer %1, Version %2'),Strip(LizPrgNummer),Strip(LizVersion)));
  WinSet(sx1(gx('109:mit dem Programm-Umfang %1'),Config));
  WinSet('');
  if Length(SysInfo.Username)>0
    then WinSet(sx1(gx('110:Sie sind angemeldet als %1.'),SysInfo.Username));
  i:=SysInfo.WinVersion and $7FFFFFFF;
  st:=gx('111:Win95/98');
  if (SysInfo.WinVersion and $80000000)=0
    then
      begin
        ver:=(i shr 8) and $00ff;
        st:=gx('112:Win-NT ')+Stri(Lo(SysInfo.WinVersion))+'.'+Stri(ver);
        if Lo(SysInfo.WinVersion)=5
          then
            begin
              st:=gx('113:Windows 2000');
              if ver>0
                then st:=st+gx('114: Vers.')+Stri(ver);
            end;
      end
    else
      begin
        ver:=(i shr 8) and $00ff;
        case i and $00FF of
         4 : if ver<10
               then st:=gx('115:Windows 95')
               else st:=gx('116:Windows 98');
         5 : st:=gx('117:Windows-ME');
         else st:=gx('118:Windows (32-Bit)');
        end;
      end;
  WinSet(gx('119:Ihr Betriebssystem ist ')+st+' .');
  WinSet(gx('120:Das Windows-Verzeichnis lautet ')+SysInfo.WindowsPath);
  WinSet(gx('121:Das System-Verzeichnis lautet ')+SysInfo.SystemPath);
  WinSet('');
  WinSet(gx('122:Ihre Legitimation steht z.Zt. auf ')+Stri(Legitimation));
  WinShowIcon(0,1,control);
end;

procedure TMain.mnExcelTestenClick(Sender: TObject);
var
  mInfo : TStringlistEx;
begin
  mInfo := TStringlistEx.Create;
  try
    TExportToExcel.StaticTestExcel(mInfo);
    LadisMessage(mInfo.Text);
  finally
    mInfo.Free;
  end;
end;

procedure TMain.mnImportVonGlobalClick(Sender: TObject);
begin
  if not CheckFreigabe then
    exit;

  if not CheckZugriff(272) then
  begin
    LadisMessage(cKeineBerechtigung + ' (272)!');
    exit;
  end;

  TImportVonGlims.StaticImport;
end;

procedure TMain.mnLaborlisteClick(Sender: TObject);
begin
  TLarborArbeitsListeForm.Execute;
end;

procedure TMain.mnMesswertImportInfoClick(Sender: TObject);
begin
  TMesswertInfoForm.StaticShowMesswertInfo()
end;

procedure TMain.mnParameterKundeClick(Sender: TObject);
begin
  if not CheckZugriff(270) then
  begin
    LadisMessage(cKeineBerechtigung + ' (270)!');
    exit;
  end;

  TParameterBrow.ShowPara();
end;

procedure TMain.mnPreiseClick(Sender: TObject);
begin
  if not CheckZugriff(273)
  then begin
    LadisMessage(cKeineBerechtigung + ' (273)!');
    exit;
  end;

  TPreisForm.StaticShowPreise();
end;

procedure TMain.mnProbenabschlussClick(Sender: TObject);
begin
  if not CheckZugriff(283)
  then begin
    LadisMessage(cKeineBerechtigung + ' (283)!');
    exit;
  end;

  Enabled := false;
  try
    TProbeManager.StaticEvalProbenAbschluss;
  finally
    Enabled := true;
  end;
end;

procedure TMain.mnProduktionDBClick(Sender: TObject);
begin
  setConnectionString(false); // false -> Kein Init-Call
end;

procedure TMain.mnPruefAuftragslisteClick(Sender: TObject);
begin
  if not CheckZugriff(280)
  then begin
    LadisMessage(cKeineBerechtigung + ' (280)!');
    exit;
  end;

  TPruefBrow.StaticShow;
end;

procedure TMain.mnTestDBClick(Sender: TObject);
begin
  setConnectionString(false); // false -> Kein Init-Call
end;

procedure TMain.mnVorblaetterClick(Sender: TObject);
begin
  TVorblattManager.StaticShowVorblatt(false, // aOkButtonVisible
                                      0, // aAnalyseID
                                      0, // aAnalyseVorblattID
                                      false, // aShowModal
                                      Handle, // aCallerHandle
                                      'Vorblätter'
                                      );
end;

procedure TMain.mnWirkstoffVerwaltungClick(Sender: TObject);
begin
  TWirkstoffForm.StaticShow()
end;

procedure TMain.Monate1Click(Sender: TObject);
begin
  TPrognose.StaticDoPrognoseAktuellerMonat(true); // true ->  // Mit Prognose-Protokoll
end;

procedure TMain.LiesMichClick(Sender: TObject);
var RM : TReadMeText;
begin
  Application.CreateForm(TReadMeText,RM);
  RM.Show;
end;

procedure TMain.HilfInformationClick(Sender: TObject);
var i,control : integer;
    w1,w2,w3,w4 : dword;
    st : string;
    pc : pchar;
{$WARN SYMBOL_DEPRECATED OFF}
    //tm : THeapStatus;        //MD 05.08.2011 Das Symbol wird von Delphi als veraltet erkannt. Im FastMM4 wird es aber noch geführt.
{$WARN SYMBOL_DEPRECATED ON}
    MMState: TMemoryManagerState;   //MD 05.08.2011
    MCount, MSize: Cardinal;        //MD 05.08.2011
begin
  WinClr(gx('123:Programm-Informationen'));
  WinSet(gx('124:ISEB-Auftragsanalytik'));
  WinSet(gx('125:Dieses Programm heißt ')+ExtractFileName(paramstr(0)));
  WinSet(gx('126:und läuft im Verzeichnis ')+OrigDirVz);
  st:=ExtractFileDir(Paramstr(0));
  i:=pos(':\',st); if i>0 then delete(st,i+2,255) else st:='C:\';
  st:=st+#0;
  pc:=addr(st[1]);
//MD  05.08.2011 Beginn
  GetMemoryManagerState(MMState);
  MCount:= MMState.AllocatedMediumBlockCount + MMState.AllocatedLargeBlockCount;
  MSize:= MMState.TotalAllocatedMediumBlockSize + mmstate.TotalAllocatedLargeBlockSize;
//MD 05.08.2011 Ende
  GetDiskFreeSpace(pc,w1,w2,w3,w4);
  WinSet(sx2(gx('127:Auf der Festplatte %1 sind noch %2 Bytes frei.'),pc,Strr(1.0*w1*w2*w3)));
  WinSet(sx2(gx('128:Es sind %1 Speicherblöcke mit %2 Bytes belegt.'),Stri(MCount),Stri(MSize)));   //MD 05.08.2011
  if Vali(LizPrgNummer)=9999   {##}
    then
      begin
       { tm:=FastMM4.FastGetHeapStatus;        //MD 05.08.2011
        WinSet('TotalMem='+IntToStr(tm.TotalAddrSpace)+
         '  TotalUncommitted='+IntToStr(tm.TotalUncommitted)+
         '  TotalCommitted='+IntToStr(tm.TotalCommitted));
        WinSet('TotalAllocated='+IntToStr(tm.TotalAllocated)+
         '  TotalFree='+IntToStr(tm.TotalFree));
        WinSet('FreeBig='+IntToStr(tm.FreeBig)+
         '  FreeSmall='+IntToStr(tm.FreeSmall)+
         '  FreeUnused='+IntToStr(tm.Unused));
        WinSet('Overhead='+IntToStr(tm.Overhead)+
         '  HeapErrorCode='+IntToStr(tm.HeapErrorCode)); {}
      end;   {##}

  WinSet(gx('129:Die laufende PC-Nr. (Programm-Instanznummer) ist ')+Stri(PCnr));
  if PCnr<>1
    then
      WinSet(gx('130:Falls Sie nicht im Netzwerk arbeiten, sollten Sie den Befehl /CLRNET beim Start angeben !'));
  WinSet('');
  WinSet(gx('131:Folgende statistische Daten wurden bislang verzeichnet:'));
  Fix.Load;
  for i:=1 to 10 do
    Fix.Fixdata.Statistik[i]:=Fix.Fixdata.Statistik[i]+FStatistik[i];
  Fix.Save;
  Clear(FStatistik,SizeOf(FStatistik));
  with Fix.Fixdata do
    begin                       // für ein Hilfefenster eingestellt !!
      WinSet(gx('132:Anzahl Suchverzeichnis -read-           : ')+stri(Statistik[1]));
      WinSet(gx('133:Anzahl Suchverzeichnis -write-           : ')+stri(Statistik[2]));
      WinSet(gx('134:Anzahl Schlüsselsuche-Zugriffe         : ')+stri(Statistik[3]));
      WinSet(gx('135:Anzahl Schlüsselsuche -direkt-          : ')+stri(Statistik[7]));
      WinSet(gx('136:Anzahl Schlüssel -einfügen/löschen- : ')+stri(Statistik[8]));
      WinSet(gx('137:Anzahl Zuweisen einer Datei              : ')+stri(Statistik[4]));
      WinSet(gx('138:Anzahl Sperren einer Datei                : ')+stri(Statistik[5]));
      WinSet(gx('139:Anzahl Sperrversuche                        : ')+stri(Statistik[6]));
    end;
  WinSet(gx('140:Diese statistischen Daten können nun gelöscht werden.'));
  WinSet(gx('141:Statistik löschen ?'));
  WinShowIcon(1,1,control);
  if control=1 then exit;
  Fix.Load;
  Clear(Fix.Fixdata.Statistik,SizeOf(Fix.Fixdata.Statistik));
  Fix.Save;
  Clear(FStatistik,SizeOf(FStatistik));
end;

procedure TMain.PrognosePIListe2Click(Sender: TObject);
begin
  TPrognosePI_ListForm.StaticExecute;
end;

procedure TMain.Prognosereparieren1Click(Sender: TObject);
var
  mOrgInitialDir,
  mOrgFileName: string;
begin
  try
    OpenDialog.InitialDir := NormDirVz;
    OpenDialog.FileName := 'Prognose-neu-berechnen.txt';
    if OpenDialog.Execute
    then begin
      Screen.Cursor := crHourGlass;
      TPrognose.StaticDoRepairFromFile(OpenDialog.FileName,
                                       Zugriff.Nummer,
                                       true  // MitProtokoll
                                       );
      LadisMessage('Prognose-Reparatur abgeschlossen!', TMsgDlgType.mtInformation);
    end;
  finally
    Screen.Cursor := crDefault;
    OpenDialog.InitialDir := mOrgInitialDir;
    OpenDialog.FileName := mOrgFileName;
  end;
end;

procedure TMain.Programmtest1Click(Sender: TObject);
var NetJobNr : integer;
begin
  NetJobNr:=AddJob(self,'Testprogramm',1);    //##
  if NetJobNr=0 then exit;
  Cursor:=crHourGlass;
  Delay(0);
  Calls.TestNet;   // Routine steht in Calls.pas ...
  Cursor:=crDefault;
  DelJob(NetJobNr);
end;


procedure TMain.HeristoKonfigClick(Sender: TObject);
begin
  if not Assigned(fHeristoKonfig) then
  begin
    fHeristoKonfig := THeristoKonifg.Create(Application);
    fHeristoKonfig.Show;
  end
  else
    fHeristoKonfig.BringToFront;
end;

procedure TMain.HilfDiskverzClick(Sender: TObject);
procedure KundenNummernUmsetzen; {##}
var i : integer;
    KuSatz : KundenType;
    st : string;
begin
  WinClr('Umsetzen der Kundennummern');
  WinSet('Die Kundennummern werden von 6-stellig auf 5-stellig umgesetzt.');
  WinShowIcon(3,5,i);
  if i<>0 then exit;

  for i:=1 to fFilesize(fKunden)-1 do
    begin
      fSeek(fKunden,i);
      fRead(fKunden,KuSatz);
      st:=Stri(KuSatz.Nummer);
      if Length(st)=6
        then
          begin
            if Copy(st,4,1)='0'
              then Delete(st,4,1)
              else Delete(st,2,1);
            KuSatz.Nummer:=Vali(st);
            fSeek(fKunden,i);
            fWrite(fKunden,KuSatz);
          end;
    end;
  ZurInfo('Fertig. Die Daten werden jetzt reorganisiert...');
  Reorganisieren(gProgrammStartZeitpunkt,
                 false,
                 false,
                 false,
                 nil // TMessageReceiverPrc
                 );
end;
procedure PaNrAufbauen;
var i,sn,KuNr : integer;
    PSatz : PruefType;
    PiSatz : ProbenType;
    FaSatz : FaktuType;
    //AnSatz : AnalyseType;
    //KuSatz : KundenType;
begin
  if NetLock(fFaktu,-1,0)
    then
      begin
        FaktuVz.Lock;
        //FaktuVz.Init;
        //fTruncate(fFaktu,1);
        try
          for i:=1 to fFilesize(fPruef)-1 do
            begin
              fSeek(fPruef,i);
              fRead(fPruef,PSatz);
              if PSatz.PaNr>0
                then
                  begin
                    sn:=FaktuVz.ReadInt(PSatz.PaNr);
                    if sn=0
                      then
                        begin
                          Clear(FaSatz,Sizeof(FaSatz));
                          FaSatz.PaNr:=PSatz.PaNr;
                          FaSatz.PiDat:=PSatz.PiDat;

                          GetProbe(PSatz.PiDat,0,PSatz.PiLfd,PiSatz);
                          KuNr:=GetKuNrFuerAuftrag(PSatz.ULfd,PiSatz);
                          FaSatz.KuNr:=KuNr;
                          if (FaSatz.PiDat<DatumVali(Datum)) and (PiSatz.Abgeschlossen=1)
                            then FaSatz.FaktuDat:=FaSatz.PiDat;
                          sn:=fFilesize(fFaktu);
                          fSeek(fFaktu,sn);
                          fWrite(fFaktu,FaSatz);
                          FaktuVz.InsertInt(FaSatz.PaNr,sn);
                        end
                      else
                        begin
                          //fSeek(fFaktu,sn);
                          //fRead(fFaktu,FaSatz);
                          //KuNr:=FaSatz.KuNr;
                        end;
                   { GetKunde(KuNr,KuSatz);
                    j:=AnalyseVz.ReadInt(PSatz.Analyseart);
                    LoadAnalyseArt(j,AnSatz);
                    j:=KuSatz.PreisKategorie;
                    if (j<1) or (j>10) then j:=1;
                    FaSatz.AnzahlPBs:=FaSatz.AnzahlPBs+1;
                    FaSatz.Endpreis:=Round(FaSatz.Endpreis+AnSatz.VkPreis[j]);}
                  end;
            end;
          Clear(FaSatz,Sizeof(FaSatz));
          fSeek(fFaktu,0);
          fWrite(fFaktu,FaSatz);
        finally
          Netunlock(fFaktu,-1,0);
        end;
        ZurInfo('Die Fakturierungsliste ist neu aufgebaut worden und enthält '+
                Stri(fFilesize(fFaktu)-1)+' Datensätze.');
      end;
end;        {##}

procedure TestZugriff;   {##}
  var i,panr : integer;
      fs : TFilestream;
      zz : integer;
begin
  panr:=0;
  zz:=0;  // als Durchlaufzähler
  repeat
      repeat
          i:=0;
          panr:=0;
          fs:=nil;
          try
            fs:=TFileStream.Create(NormDirVz+'PANR.DES',fmOpenReadWrite or fmShareExclusive);
            i:=1;
            fs.Position:=0;
            fs.Read(PaNr,4);
            i:=2;
            PaNr:=PaNr+1;
            fs.Position:=0;
            fs.Write(PaNr,4);
            i:=3;
            fs.Free;
            i:=4;
            fs:=nil;
            Sleep(10);
          except
            on EFOpenError do begin Sleep(100); zz:=zz+1; end    // auf Zugriff warten
            else
              begin
                case i of
                  0 : trace('Fehler beim Öffnen, R/W nicht möglich');
                  1 : trace('geöffnet, aber read nicht möglich');
                  2 : trace('gelesen, aber write nicht möglich');
                  3 : trace('r/w ok, aber schließen nicht möglich');
                end;
                zz:=zz+1;
                Sleep(100);
                if fs<>nil then fs.Free;
              end;
          end;
      until (PaNr>0) or (zz>200);  // max. 2 Sekunden warten oder Nr ok
      trace('PaNr='+Stri(PaNr));
  until PaNr>10000;
  zurinfo('Fertig.');
end;
procedure Test1screen;
  var i : integer;
      buf : array [1..200] of char;
      pt,mp : pointer;
      ca, nSize : nativeUInt; //Cardinal;
      hwnd : nativeUInt; //Cardinal;
      pc : pchar;
begin
  i:=GetDesktopWindow;  // Handle des Desktop-Screens
  WinClr('Test');
  //WinSet('Desktop-hwnd='+stri(i));
  getmem(pc,200);
  i:=GetTopWindow(i);
  //winset('child='+stri(i));
  repeat
    GetClassName(i,pc,200);
    GetWindowThreadProcessId(i,@hwnd);
    Clear(buf,sizeof(buf));
    pt:=addr(buf);
    mp:=pointer($100);
    nSize:= 200;
    ReadProcessMemory(hwnd,@mp,pt,nSize,ca);
    winset('handle='+stri(i)+'  '+pc+' pid='+IntToStr(hwnd)+
           '  buf='+IntToHex(Ord(buf[1]),2)+'  ca='+stri(ca));
    if ups(pc)<>'TOOLTIPS'
    then
    //if ca<>0
    //if hwnd=application.Handle
    if Pos('TTY',ups(pc))>0
    then
    winset('TTY handle='+stri(i)+'  '+pc+' pid='+IntToStr(hwnd)+
           '  buf='+IntToHex(Ord(buf[1]),2)+'  ca='+stri(ca));
   { j:=Integer(FindNextControl(TWinControl(i),true,true,true));
    winset('findnextcontrol='+stri(j));
    {with j as TForm do
       bm:=Getformimage;
    bm.SaveToFile('HARDCOPY');}

    i:=getnextwindow(i,GW_HWNDNEXT);
    //winset('next handle='+stri(i));
  until i=0;

  WinShowIcon(0,1,i);
end;
procedure TestBlockread;
var vz : TMVerz;
    i : integer;
    j : integer;
begin
  vz:=TMverz.Create;
  vz.Assign('test.ves',4,0);
  if vz.Anzahl<800000
    then
      begin
        vz.Init;
        vz.Lock;
        for i:=vz.Anzahl+1 to 800000 do vz.InsertIntTemp(i,i);
        vz.Save;
        vz.Unlock;
      end;
  i:=vz.ReadInt(1000);
  j:=vz.ReadInt(500000);
  if i<>1000 then trace('1000 falsch');
  if j<>500000 then trace('500000 falsch');
  i:=vz.Anzahl+2+PcNr;
  vz.InsertInt(i,i-1-PcNr);
  trace('nun '+Stri(vz.Anzahl)+' Werte vorhanden.');
  vz.Unassign;
end;
procedure TestBarcode;
var y : integer;
    st,art : string;
    Drucker : TDru;
    bm : TBitmap;
begin
  Drucker:=TDru.Create();
  Drucker.Titel:='Barcode';
  Drucker.Reset(0);
  Drucker.Startpage(2,0,0);
  Drucker.PrintStand('Barcode-Test');
  art:='PI';
  y:=1;
  repeat
    art:=Ups(Strip(InputBox('Barcode erstellen','Art PI, PB, KU, FA, PA, BS, PK',art)));
    st:=Strip(InputBox('Barcode erstellen','Ziffernfolge für Barcode',''));
    if Length(st)>0
      then
        begin
          y:=y+5;
          bm:=MakeBarcode(art,st);  // Test für Barcode
          Drucker.BildXY(1,y,bm,2);
          Drucker.PrintXYreal(1,y+1.8,Art+st);
          bm.Free;
        end;
  until Length(st)=0;
  Drucker.Preview;
  Drucker.Free;
end;
procedure TestNetzwerk;
var i,j,k,z : integer;
    found : boolean;
    vz : TMverz;
    Film : TFilmanzeige;
    procedure Snap(fn:string);
    var i,j : integer;
        Stl : TStringlist;
    begin
      Stl:=TStringlist.Create;
      vz.GetStlListe(Stl);
      Stl.SaveToFile(fn);
      j:=-1;
      for i:=0 to Stl.Count-1 do
        if ValNr(Stl[i])<j
          then ZurInfo('Fehler: Sortierung ist falsch!')
          else j:=ValNr(Stl[i]);
      Stl.Free;
    end;
begin
  vz:=TMverz.Create;
  vz.Assign('testnet.ves',4,0);
  Application.CreateForm(TFilmanzeige,Film);
  z:=0;
  Film.Run(0);
  repeat
    i:=vz.Anzahl;
    Main.StatusZeile.Panels[1].Text:='Schlüssel einfügen';
    while i<1000 do
      begin
        i:=i+1;
        j:=ValNr(Strr(Random(10000000)));
        z:=z+1;  // 1 Satz hinzugefügt
        //copyfile('testnet.ves','testnet.bak',false);
        vz.InsertInt(j,i);
        //if i=900 then Snap('Testneti.txt');
        if Film.Abbruch then break;
      end;
    Main.StatusZeile.Panels[1].Text:='Schlüssel entfernen';
    i:=vz.Anzahl;
    while (i>100) and (vz.anzahl>10) do
      begin
        i:=i-1;
        j:=ValNr(Strr(Random(10000000)));
        vz.SearchInt(j,k,found);
        k:=vz.ReadInt(j);   // irgendeinen Satz gefunden
        if k>0
          then
            begin
              //Snap('Testneti.txt');
              //l:=vz.Anzahl;
              vz.DeleteInt(j,k);  // gefundenen Satz löschen
              //if l=800 then Snap('Testnetd.txt');
              //if vz.Anzahl<>l-1
              //  then trace('nicht gelöscht: Anzahl='+stri(vz.Anzahl));
              z:=z-1;
            end;
        if Film.Abbruch then break;
      end;
    Sleep(100);
    trace(Stri(z)+' Elemente, jetzt '+Stri(vz.Anzahl)+' Elemente vorhanden am/um '+DateTimeToStr(Now));
  until Film.Abbruch=true;
  Film.Free;
  Snap('Testnet.txt');
  ZurInfo('Die Zahl der Elemente wurde um '+Stri(z)+' verändert. Nun vorhanden: '+Stri(vz.Anzahl));
  vz.Unassign;
end;
procedure TestSearchStr;
var i,n1,n2 : integer;
    s1,s2 : astring;
    b1,b2 : boolean;
    vz : TMVerz;
begin
  vz:=TMverz.Create;
  vz.Assign('testnet.ves',8,1);
  vz.Init;
  vz.Lock;
  for i:=1 to 10000 do
    vz.InsertStrTemp(Stri(i*2),i);
  vz.Save;
  vz.UnLock;
  ZurInfo('1.Teil fertig.');
  for i:=1 to 20002 do
    begin
      s1:=Stri(i); s2:=s1;
      vz.SearchStr(s1,n1,b1);      // <1 Sek.
      vz.SearchStrOld(s2,n2,b2);   // 114 Sek.
      if (Strip(s1)<>Strip(s2)) or (n1<>n2) or (b1<>b2)
        then trace('Unterschied gefunden');
    end;
  ZurInfo('Fertig.');
end;
procedure PollenErweitern;
var i,z : integer;
    Stl : TStringlist;
begin
  Stl:=TStringlist.Create;
  Stl.Loadfromfile('A:POLLEN.TXT');
  z:=0;
  for i:=0 to Stl.Count-1 do
    begin
      z:=z+2;
      Stl[i]:=Stri(z)+'='+Stl[i];
    end;
  Stl.Savetofile('A:POLLEN.TXT');
  Stl.Free;
end;
procedure Schrifttest;
var i : integer;
    st : astring;
    Drucker : TDru;
    bm : TBitmap;
begin
  Drucker:=TDru.Create();
  Drucker.Reset(0);
  Drucker.StartPage(2,0,0);
  Drucker.PrintStand('Schriftzeichen');
  Drucker.SetSchrift(40,0,0,'Arial');
  bm:=TBitmap.Create;
  bm.LoadFromFile('pdf\ApplicaRahmen.bmp');
  Drucker.BildXY(-4,3,bm,1.8);
  bm.Free;
  st:='';
  for i:=128 to 199 do st:=st+chr(i);
  Drucker.Printline(st);
  st:='';
  for i:=200 to 255 do st:=st+chr(i);
  Drucker.Printline(st);
  Drucker.SetSchrift(40,0,0,'Courier New');
  st:='';
  for i:=128 to 199 do st:=st+chr(i);
  Drucker.Printline(st);
  st:='';
  for i:=200 to 255 do st:=st+chr(i);
  Drucker.Printline(st);
  Drucker.SetSchrift(40,0,0,'Symbol');
  st:='';
  for i:=128 to 199 do st:=st+chr(i);
  Drucker.Printline(st);
  st:='';
  for i:=200 to 255 do st:=st+chr(i);
  Drucker.Printline(st);
  Drucker.Printline(#178);
  Drucker.Printline(#179);  // >= -Zeichen gesucht
  Drucker.Printline(#180);
  Drucker.PrintNewPage;
  Drucker.Preview;
  Drucker.Free;
end;
procedure UnterschriftVerschluesseln;
       var i,mx : integer;
           b4 : array [1..4] of byte;
           fn : string;
           fs : TFileStream;
           ms : TMemorystream;
begin
  for i:=0 to 10 do
    begin
      fn:=NormDirvz+'Untersch\Unt'+Stri(i);
      if FileExists(fn+'.BMP')
       then
        begin
         ms:=TMemorystream.Create;
         fs:=TFileStream.Create(fn+'.BMP',fmOpenRead or fmShareDenyNone);
         mx:=fs.Size;
         while fs.Position<mx do
           begin
             fs.Read(b4,4);
                   b4[1]:=b4[1] xor $37;
                   b4[2]:=b4[2] xor $88;
                   b4[3]:=b4[3] xor $26;
                   b4[4]:=b4[4] xor $14;
             ms.Write(b4,4);
           end;
         fs.Free;
         ms.SaveToFile(fn+'.DES');
         ms.Free;
        end;
    end;
end;
procedure DruckeBildText;
var bm : TBitmap;
    Drucker : TDru;
begin
  bm:=TBitmap.Create;
  bm.LoadFromFile('bmtest.bmp');
  Drucker:=TDru.Create();
  Drucker.Reset(0);
  Drucker.StartPage(2,0,0);
  Drucker.SetSchrift(40,0,0,'Arial');
  Drucker.PrintXY(1,1,'Testausdruck');
  Drucker.BildXY(1,5,bm,4);
  Drucker.BildXYalternativ(5,5,bm,4);
  Drucker.BildXYalternativ(1,8,bm,4);
  Drucker.BildXY(5,8,bm,4);
  Drucker.Preview;
  Drucker.Free;
  bm.Free;
end;
procedure GoebberAnalysearten;
var i,j,nr,lastnr : integer;
    b : boolean;
    AStl,GStl : TStringlist;
    function GetParam(pnr:integer; st:Ansistring) : integer;
    var i : integer;
        sh : string;
        Stl : TStringlist;
    begin
      Result:=0;
      Stl:=TStringlist.Create;
      st:=st+';';
      sh:='';
      for i:=1 to Length(st) do
        if st[i]=';'
          then begin Stl.Add(sh); sh:=''; end
          else sh:=sh+st[i];
      if pnr<=Stl.Count
        then
          begin
            sh:=Stl[pnr-1];
            if Copy(sh,1,1)='"' then Delete(sh,1,1);
            Result:=ValNr(Strip(sh));
          end;
      Stl.Free;
    end;
begin
  AStl:=TStringlist.Create;
  GStl:=TStringlist.Create;
  AStl.LoadFromFile(NormDirVz+'ANALYSEN.TXT');
  GStl.LoadFromFile(NormDirVz+'ATEST.TXT');
  lastnr:=0; b:=false;
  for i:=0 to AStl.Count-1 do
    begin
      nr:=GetParam(1,AStl[i]);
      if nr<>lastnr
        then
          begin
            lastnr:=nr;
            b:=false;
            for j:=1 to GStl.Count-1 do
              if GetParam(8,GStl[j])=nr
                then begin b:=true; break; end;
          end;
      if b
        then
        else AStl[i]:='';
    end;
  GStl.Clear;
  for i:=0 to AStl.Count-1 do
    if Length(AStl[i])>0 then GStl.Add(AStl[i]);
  GStl.SaveToFile(NormDirVz+'ANALYSa.txt');
  GStl.Free;
  AStl.Free;
end;
procedure TestVerschluesselung;
var st : string;
begin
  st:='Hallo  ';
  VerschluesselnBuf(st[1],Length(st));
  trace(st);
  EntschluesselnBuf(st[1],Length(st));
  trace(st);

end;                         {##}
procedure AufbauSpracheausN;                                    {##}
var i,j,h,k,mx,qpos,nr,control : integer;
    st,sh,s1 : string;
    bConst,InComment,InQuote,InLocalComment,MitDoppel,InConst : boolean;
    Stl : TStringlist;
    fnStl : TStringlist;
    spStl : TStringlist;
    fiStl : TStringlist;
    sr : TSearchRec;
    Info : TInfoTextanzeige;
    function MitText(sh:string):boolean;
    var i : integer;
    begin
      Result:=false;
      for i:=1 to Length(sh) do
        if CharInSet(sh[i], ['A'..'Z','a'..'z']) then begin Result:=true; exit; end;
    end;
begin
  WinClr('Aufbau der Sprachendatei');
  if FileExists('LANG_ORG.TXT')
    then WinSet('Die Original-Datei LANG_ORG.TXT existiert bereits.');
  WinSet('Jetzt wirklich aufbauen?');
  WinShowIcon(3,3,control);
  if control<>0 then exit;

  fnStl:=TStringlist.Create;
  spStl:=TStringlist.Create;
  fiStl:=TStringlist.Create;
  if FindFirst('*.pas',faAnyfile,sr)=0
    then
      repeat
        fnStl.Add(sr.Name);
      until FindNext(sr)<>0;
  FindClose(sr);
  if FindFirst('SPRACHE\*.',faAnyfile,sr)=0
    then
      repeat
        fnStl.Add('SPRACHE\'+sr.Name);
      until FindNext(sr)<>0;
  FindClose(sr);
  fnStl.SaveToFile('Sprache\Dirvz.txt');
  zurinfo(Stri(fnStl.Count)+' Dateien gefunden');{}

  if FileExists('SprachVz.txt')
    then fnStl.LoadFromFile('SprachVz.txt');
  if FileExists('LANG_ORG.TXT')
    then spStl.LoadFromFile('LANG_ORG.TXT');
  if FileExists('Quelle.txt')
    then fiStl.LoadFromFile('Quelle.txt');
  if spStl.Count=0
    then begin spStl.Add('Original'); fiStl.Clear; fiStl.Add('Quelle'); end;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(fnStl.Count,Stri(fnStl.Count)+' Dateien durchsuchen');
  mx:=0; qpos:=0;
  for h:=0 to fnStl.Count-1 do
    begin
      Info.SetText(fnStl[h]);
      Info.Up;
      MitDoppel:=Pos('.TXT',Ups(fnStl[h]))=0; // die Sprachenteile sind in TXT-Dateien
      //fs:=TFilestream.Create(fnStl[h],fmOpenReadWrite or fmShareDenyNone);
      Stl:=TStringlist.Create;
      Stl.LoadFromFile(fnStl[h]);
      Stl.SaveToFile('Sicher\'+fnStl[h]);
      InComment:=false;
      InConst:=false;
      for j:=0 to Stl.Count-1 do
        begin
          st:=Stl[j];
          InQuote:=false;
          InLocalComment:=false;
          bConst:=Pos('//##',st)+Pos('{##}',st)>0;  // keine Übersetzung wg. Konstanten
          //i:=Pos('//',st);
          //if i>0 then Delete(st,i,Length(st));
          sh:='';
          i:=0;
          while i<Length(st) do
           begin
            i:=i+1;
            if (InQuote=false) and (InComment=false) and (Copy(st,i,2)='//')
              then InLocalComment:=true;
            if (InQuote=false) and (Copy(st,i,4)='{##}')
              then InConst:=Not(InConst);
            case st[i] of
              #39 : if (inComment=false) and (inLocalComment=false) and
                       (bConst=false) and (InConst=false)
                    then
                    begin
                      InQuote:=not(InQuote);
                      if InQuote
                        then begin qpos:=i; sh:=''; end
                        else
                          begin
                            if (MitDoppel=false) or              // in Label-Übersetzung
                               ((Length(sh)>1) and MitText(sh))  // keine Sonderzeichenketten und Char-Einträge
                              then
                                begin
                                  // hier die Quelle verändern und Text einsetzen
                                  if Length(sh)>mx then mx:=Length(sh);
                                  if MitDoppel
                                    then nr:=spStl.IndexOf(sh)
                                    else    // bei den Sprachen-Dateien auf Element-Name prüfen
                                      begin
                                        s1:=Strip(st);
                                        k:=Pos(':',s1);
                                        if k>0 then Delete(s1,k,Length(s1));
                                        s1:=fnStl[h]+' - '+s1;
                                        nr:=fiStl.IndexOf(s1);
                                        if nr>=0
                                          then spStl[nr]:=sh // den neuen Text eintragen in die Datei
                                          else
                                            begin
                                              nr:=fiStl.Count;
                                              fiStl.Add(s1);
                                              spStl.Add(sh);
                                            end;
                                      end;
                                  if nr<0
                                    then
                                      begin
                                        nr:=spStl.Count;
                                        spStl.Add(sh);
                                        if MitDoppel
                                          then fiStl.Add(fnStl[h]+' - Z.'+Stri(j)) // zusätzlich merken, wo gefunden
                                          else   // Label-Definition usw.
                                            begin
                                              sh:=Strip(st);
                                              k:=Pos(':',sh);
                                              if k>0 then Delete(sh,k,Length(sh));
                                              fiStl.Add(fnStl[h]+' - '+sh);
                                            end;
                                      end;
                                  st[qpos]:='{';  // Beginn des Strings
                                  st[i]:='}';     // hier = Ende des Strings
                                  Insert('gx('+Stri(nr)+')',st,qpos);
                                end;

                          end;
                    end;
              '{' : if InQuote=false
                      then inComment:=true;
              '}' : if InQuote=false
                      then inComment:=false;
              else
                if inQuote then sh:=sh+st[i];
            end;
           end;
          Stl[j]:=st;
        end;
      //Stl.SaveToFile(fnStl[h]);  // geändert abspeichern
      Stl.Free;
    end;
  spStl.SaveToFile('LANG_ORG.TXT');
  fiStl.SaveToFile('Quelle.txt');
  i:=spStl.Count;
  Info.Free;
  fiStl.Free;
  spStl.Free;
  fnStl.Free;
  ZurInfo('MaxLen='+Stri(mx)+'  AnzStr='+Stri(i));
end;                                                            {##}
procedure AufbauSprache;                                         {##}
var i,j,h,k,mx,qpos,MerkMx,nr,control : integer;
    fn,st,sh,s1 : string;
    b,bConst,InComment,InQuote,InLocalComment,InConst : boolean;
    IsLabel,Wiederholungslauf : boolean;
    Stl : TStringlist;
    fnStl : TStringlist;
    spStl : TStringlist;
    fiStl : TStringlist;
    Info : TInfoTextanzeige;
    //sr : TSearchRec;
    function MitText(sh:string):boolean;
    var i : integer;
    begin
      Result:=false;
      for i:=1 to Length(sh) do
        if CharInSet(sh[i], ['A'..'Z','a'..'z']) then begin Result:=true; exit; end;
    end;
    function CheckBereitsOk(sh:string):boolean;
    var i : integer;
    begin
      Result:=true;
      if sh=('PI') then exit;  // nicht übersetzen
      if sh=('PB') then exit;
      if sh=('PA') then exit;
      if sh=('ok') then exit;
      if sh=(' x') then exit;
      if sh=(' X') then exit;
      if sh=('-') then exit;   // Strich als Menütrennung
      if sh=('.DES') then exit;
      if sh=('.VES') then exit;
      if sh=('.PES') then exit;
      if sh=('.TXT') then exit;
      if sh=('.txt') then exit;
      if sh=('.BMP') then exit;
      if sh=('.EXE') then exit;
      if sh=('C:\') then exit;
      if sh=('WFIX') then exit;
      if sh=('Arial') then exit;
      if sh=('FrutigerLTStd-Light') then exit;
      if sh=('Courier New') then exit;
      Result:=false;
      for i:=1 to Length(sh) do
        case sh[i] of
         '0'..'9' : ; // ok
         ':' : begin Result:=true; exit; end;  // gx('4711:dies ist ein Text')
         else exit;  // nichts passendes gefunden
        end;
    end;
begin
  SetCurrentDir('D:\LadisI');
  WinClr('Aufbau der Sprachendatei');
  if FileExists('LANG_ORG.TXT')
    then WinSet('Die Original-Datei LANG_ORG.TXT existiert bereits.');
  WinSet('Jetzt wirklich aufbauen?');
  WinShowIcon(3,3,control);
  if control<>0 then exit;

  Wiederholungslauf:=FileExists('LANG_ORG.TXT');
  if Wiederholungslauf
    then begin ZurInfo('Ein Wiederholungslauf geht z.Zt. noch nicht.'); exit; end;

  fnStl:=TStringlist.Create;
  spStl:=TStringlist.Create;
  fiStl:=TStringlist.Create;

  {if FindFirst('*.pas',faAnyfile,sr)=0
    then
      repeat
        fnStl.Add(sr.Name);
      until FindNext(sr)<>0;
  FindClose(sr);
  if FindFirst('SPRACHE\*.TXT',faAnyfile,sr)=0
    then
      repeat
        fnStl.Add('SPRACHE\'+sr.Name);
      until FindNext(sr)<>0;
  FindClose(sr);
  fnStl.SaveToFile('L_Files.txt');
  zurinfo(Stri(fnStl.Count)+' Dateien gefunden');{}

  if FileExists('L_Files.txt')                // Dateinamen
    then fnStl.LoadFromFile('L_Files.txt');
  if FileExists('LANG_ORG.TXT')
    then spStl.LoadFromFile('LANG_ORG.TXT');  // Original-Sprachenliste
  if FileExists('L_FundSt.txt')
    then fiStl.LoadFromFile('L_FundSt.txt');  // Verzeichnis der Fundstellen
  if spStl.Count=0  // neuer Durchlauf, altes vorher löschen
    then begin spStl.Add('Original'); fiStl.Clear; fiStl.Add('Fundstelle'); end;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(fnStl.Count,Stri(fnStl.Count)+' Dateien durchsuchen');
  mx:=0; qpos:=0;
  for h:=0 to fnStl.Count-1 do
    begin
      Info.SetText(fnStl[h]);
      Info.Up;
      IsLabel:=false;
      if Pos('.TXT',Ups(fnStl[h]))>0 // die Sprachenteile sind in TXT-Dateien
        then IsLabel:=true; // auch ohne sinnvollen Text speichern, nur bei Labels
      //fs:=TFilestream.Create(fnStl[h],fmOpenReadWrite or fmShareDenyNone);
      //if Wiederholungslauf then MitDoppel:=true;
      MerkMx:=mx;  // hinterher prüfen, wie viele Elemente und Platzhalter einfügen
      Stl:=TStringlist.Create;
      fn:=fnStl[h];
      if FileExists(fn)
        then Stl.LoadFromFile(fn);
      sh:='Sicher\'+ExtractFilename(fn);
      try
        Stl.SaveToFile(sh);
        except
        ZurInfo('Datei '+sh+' kann nicht gespeichert werden.');
      end;
      InComment:=false;
      InConst:=false;
      for j:=0 to Stl.Count-1 do
        begin
          st:=Stl[j];
          InQuote:=false;
          InLocalComment:=false;
          bConst:=Pos('//##',st)+Pos('{##}',st)>0;  // keine Übersetzung wg. Konstanten
          //i:=Pos('//',st);
          //if i>0 then Delete(st,i,Length(st));
          sh:='';
          i:=0;
          while i<Length(st) do
           begin
            i:=i+1;
            if (InQuote=false) and (InComment=false) and (Copy(st,i,2)='//')
              then InLocalComment:=true;
            if (InQuote=false) and (Copy(st,i,4)='{##}')
              then InConst:=Not(InConst);
            case st[i] of
              #39 : if (inComment=false) and (inLocalComment=false) and
                       (bConst=false) and (InConst=false)
                    then
                    begin
                      InQuote:=not(InQuote);
                      if InQuote
                        then begin qpos:=i; sh:=''; end
                        else
                          begin
                            b:=false;
                            if IsLabel
                              then b:=true // ja, jedes Label übersetzen bzw. eintragen
                              else
                                if ((Length(sh)>1) and MitText(sh))  // keine Sonderzeichenketten und Char-Einträge
                                  then b:=true;  // ja, dieser Punkt soll übersetzt werden
                            if CheckBereitsOk(sh) then b:=false; // falls bereits übersetzt
                            if b
                              then
                                begin
                                  // hier die Quelle verändern und Text einsetzen
                                  if Length(sh)>mx then mx:=Length(sh);
                                  if IsLabel
                                    then      // bei Label-Dateien nach dem Statement suchen
                                      begin
                                        s1:=Strip(st);
                                        k:=Pos(':',s1);
                                        if k>0 then Delete(s1,k,Length(s1));
                                        s1:=fn+' - '+s1;
                                        if Lefts(s1,8)='SPRACHE\' then Delete(s1,1,8);
                                        nr:=fiStl.IndexOf(s1); // Label-Deklaration suchen
                                        if nr>=0
                                          then spStl[nr]:=sh // den neuen Text eintragen in die Datei
                                          else               // neues Label gefunden, neuen Eintrag
                                            begin
                                              nr:=fiStl.Count;
                                              fiStl.Add(s1);
                                              spStl.Add(sh);
                                            end;
                                      end
                                    else    // bei den pas-Dateien eine Wiederholung suchen
                                      begin // 17.12.2010: alles einzeln speichern, keine Doppelbelegung
                                        nr:=-1;
                                      end;
                                  if nr<0
                                    then  // ist neu, jetzt anfügen
                                      begin
                                        nr:=spStl.Count;
                                        spStl.Add(sh);
                                        if IsLabel=false
                                          then fiStl.Add(fn+' - Z.'+Stri(j)) // zusätzlich merken, wo gefunden
                                          else   // Label-Definition usw.
                                            begin
                                              sh:=Strip(st);
                                              k:=Pos(':',sh);  // Deklarationszeichen suchen
                                              if k>0 then Delete(sh,k,Length(sh));
                                              s1:=fn;
                                              fiStl.Add(s1+' - '+sh); // ohne Unterordner
                                            end;
                                      end;
                                  st[qpos]:=':';  // Beginn des Strings
                                  //st[i]:='}';     // hier = Ende des Strings
                                  i:=i+1;         // auf Folgestelle hinter Anf.zeichen setzen
                                  Insert(')',st,i); // hinten schließende Klammer anfügen
                                  Insert('gx('+#39+Stri(nr),st,qpos); // gx('4711:dies ist der Text')
                                  i:=i+Length('gx('+#39+Stri(nr));
                                end;

                          end;
                    end;
              '{' : if InQuote=false
                      then inComment:=true;
              '}' : if InQuote=false
                      then inComment:=false;
              else
                if inQuote then sh:=sh+st[i];
            end;
           end;
          Stl[j]:=st;
        end;
      //Stl.SaveToFile('test\'+ExtractFileName(fn));  // geändert abspeichern, hier als Test
      Stl.SaveToFile(fnStl[h]);  // geändert abspeichern, sicherheitshalber rauslassen
      Stl.Free;
      s1:=fn+' - Reserve';
      if Lefts(s1,8)='SPRACHE\' then Delete(s1,1,8);
      spStl.Add('');
      fiStl.Add(s1);
      if mx-MerkMx>10
        then
          begin
            spStl.Add('');
            fiStl.Add(s1);
          end;
      if mx-MerkMx>20
        then
          begin
            spStl.Add('');
            fiStl.Add(s1);
          end;
      if mx-MerkMx>30
        then
          begin
            spStl.Add('');
            fiStl.Add(s1);
          end;
    end;
  spStl.SaveToFile('LANG_ORG.TXT');
  fiStl.SaveToFile('L_FundSt.txt');
  i:=spStl.Count;
  Info.Free;
  fiStl.Free;
  spStl.Free;
  fnStl.Free;
  ZurInfo('MaxLen='+Stri(mx)+'  AnzStr='+Stri(i));
  SetCurrentDir(OrigDirVz);
end;                                                              {##}
procedure AutoTranslate;                                          {##}
var i,j,k,z : integer;
    mxd,mxfr : integer;
    sh : ansistring;
    StlD,StlE,StlFr : TStringlist;
begin
  if FileExists('LANG_EN.TXT')=false
    then begin ZurInfo('Die englische Textdatei fehlt.'); exit; end;
  StlD:=TStringlist.Create;
  StlE:=TStringlist.Create;
  StlFr:=TStringlist.Create;
  StlD.LoadFromFile('LALTD.TXT');
  StlE.LoadFromFile('LALTE.TXT');
  StlFr.LoadFromFile('LANG_EN.TXT');
  mxd:=StlD.Count;

  mxfr:=StlFr.Count;
  z:=0;
  for k:=1 to mxfr-1 do
    if Length(StlFr[k])>0
      then
        begin
          StatusZeile.Panels[1].Text:=Stri(k)+'/'+Stri(mxfr-1);
          sh:=StlFr[k];
          j:=StlD.IndexOf(sh);
          if j=0
            then
              begin
                sh:=Strip(sh);
                for i:=1 to mxd-1 do
                 if sh=Strip(StlD[i])
                  then begin j:=i; break; end;
              end;
          if j=0
            then
              begin
                sh:=Ups(sh);
                for i:=1 to mxd-1 do
                 if sh=Ups(Strip(StlD[i]))
                  then begin j:=i; break; end;
              end;
          if j>0
            then
              begin
                sh:=StlE[j];
                StlFr[k]:=sh;
                z:=z+1;
              end;
        end;

  StlFr.SaveToFile('LANG_EN.TXT');
  StlFr.Free;
  StlD.Free;
  StlE.Free;
  ZurInfo(Stri(z)+' Textzeilen wurden übersetzt.');
end;
procedure AnalysenEinlesen;
type
  OldAnalyseType = record
                    Nummer : integer;
                    AnzahlWerte : integer;  // bestimmt die Satzlänge der Datei
                    Oberbegriff : char30;
                    Aenderungsdat : TDateTime;
                    LangtextD : char80;
                    Kurztext : char8;
                    StrukturArt : integer;            // 1..999 als 1.01 bis 9.99
                    VkPreis : array [1..10] of real;  // für später
                    WerteDarstellung : integer;       // Prüfbericht Werteblock
                    ErgebnisDarstellung : integer;    // Prüfbericht Endergebnis
                    Deaktiviert : byte;               // 0=nein, 1=deakt-D, 2=deakt-Engl.
                    Nachkommastellen : byte;          // 0=ohne, 1.. Zahl der Nachkommastellen
                    LebensmittelHinweis : byte;       // 0=nein, 1=ja ausdrucken
                    ProbenscheinMitSollwert : byte;   // 0=nein, 1=ja: Min/Max/Soll
                    UntersuchungsDauer : TTime;       // voraussichtliche Dauer
                    LangtextE : char80;
                    Unterauftrag : byte;              // ab 17.01.04 für automatische Vorbelegung
                    Akkreditiert : byte;              // dto
                    ProbenMenge  : word;              // in Gramm, für Preisliste+Angebote
                    WerteDatei   : byte;              // ab 18.02.08 bei 13: 0=Schwermetalle, 1=Pestizide usw
                    AdditionalInfo : byte;            // ab 16.02.08 für zusätzlichen AI mit Reportgrenzen
                    LaborGruppe  : word;              // ab 14.02.05 wg. geteilten Probenbegleitschein
                    GueltigAb    : TTag;              // ab 15.02.05 wg. Änderung ab Tag
                    PreislisteSel: char4;             // ab 15.11.07 Buchstaben ABCD, auf welcher Preisl
                    //Kostenstelle_: integer;
                    Einwaage     : array [1..200] of char; // ab 04.04.05 für Probenbegleitschein
                    MaxRabatt    : byte;              // ab 25.07.06 z.B. 15% für autom.Faktu
                    Kostenstellen : array [1..3] of record  // ab 24.11.06
                                                      Kostenstelle:integer;
                                                      Anteil : word;
                                                    end;
                    Unterauftragnehmer : char100;   // ab 27.04.07 für Probenbegleitschein
                    Notizen : array [1..200] of char;  // ab 24.09.07 Antje nur zur Info
                    BiodataKoSt : integer;             // ab 04.08.2009 anders buchen, falls Biodata
                    BiodataKonto: array [1..3] of integer; // ab 04.08.2009 dto
                    Reserve : array [862..1000] of byte;
                    //KurzMethode : char20;
                    Teil : array [1..50] of record
                                                BezeichnungD : char40; // auf 40 Stellen erweitern!
                                                BezeichnungE : char40;      // dto
                                                MinWertGruen : real;  // neu ab 10.09.04
                                                MaxWertGruen : real;  // ehemals Sollwert
                                                MinWertGelb : real;
                                                MaxWertGelb : real;
                                                MaxWertNn : real;  // von 0 - xx wird n.n. ausgegeben
                                                MaxWertNb : real;  // von 0 - xx wird n.b. ausgegeben
                                                Einheit   : char20;
                                                Methode   : char40;
                                                Verfahren : integer;
                                                Formel    : char10; // für Formelauswertung 1+2
                                                NdTextD   : char16; // nd=<2mg/kg  ??
                                                AccNac    : byte;   // 0=nac, 1=acc 16.09.09
                                                Reserve   : array [1..1] of byte;
                                            end;  // je 220 Bytes
                end;    // 10000 Bytes

var i,j,sn,z : integer;
    fn,st : string;
    Analyse : AnalyseType;
    Alt : OldAnalyseType;
    fs : TFilestream;
    vStl : TStringlist;
    function GetMethodeNr(vf:integer; st:string) : integer;
    var i : integer;
        Methode : MethodeType;
        sh,sd,se : string;
    begin
      Result:=0;
      sh:=''; sd:=''; se:='';
      if vf>0
        then
          for i:=0 to vStl.Count-1 do
            if ValNr(vStl[i])=vf then sh:=vStl[i];
      i:=Pos('=',sh); if i>0 then Delete(sh,1,i);
      i:=Pos('|',sh);
      if i>0
        then begin sd:=Strip(Copy(sh,1,i-1)); se:=Strip(Copy(sh,i+1,Length(sh))); end
        else sd:=Strip(sh);

      st:=strip(st);
      if Length(st)=0 then exit;
      for i:=1 to fFilesize(fMethode)-1 do
        begin
          LoadMethode(i,Methode);
          if (Strip(Methode.Methode)=Lefts(st,Sizeof(Methode.Methode))) and
             (Strip(Methode.VerfahrenD)=sd) and
             (Strip(Methode.VerfahrenE)=se)
            then begin Result:=i; exit; end;
        end;
      Result:=fFilesize(fMethode);
      Clear(Methode,Sizeof(Methode));
      Methode.Nummer:=Result;
      sh:='';
      if vf>0 then sh:=' VF '+Stri(vf);
      SetStr(st+sh,Methode.Bezeichnung,Sizeof(Methode.Bezeichnung));
      SetStr(st,Methode.Methode,Sizeof(Methode.Methode));
      SetStr(sd,Methode.VerfahrenD,Sizeof(Methode.VerfahrenD));
      SetStr(se,Methode.VerfahrenE,Sizeof(Methode.VerfahrenE));
      SaveMethode(Result,Methode);
    end;
begin
  fn:='ANAlt.des';  // Defanaly.des in Ladis
  if Fileexists(fn)=false
    then begin ZurInfo(fn+' ex. nicht'); exit; end;
  vStl:=TStringlist.Create;
  st:='VFalt.des';  // Methoden.txt in Ladis
  if Fileexists(st)
    then vStl.LoadFromFile(st);

  fs:=TFilestream.Create(fn,fmOpenRead or fmShareDenyNone);
  z:=0;
  for sn:=1 to (fs.Size div Sizeof(Alt))-1 do
    begin
      fs.Position:=sn*Sizeof(Alt);
      fs.Read(Alt,Sizeof(Alt));
      if (Alt.Nummer>0) and (Alt.Deaktiviert=0)
        then
          begin
            Clear(Analyse,Sizeof(Analyse));
            Analyse.Nummer:=Vali('01'+Rights('000000'+Stri(Alt.Nummer),6)+'0');
            Analyse.AnzahlWerte:=Alt.AnzahlWerte;
            Analyse.Oberbegriff:=Alt.Oberbegriff;
            Analyse.Kurztext:=Alt.Kurztext;
            Analyse.LangtextD:=Alt.LangtextD;
            Analyse.LangtextE:=Alt.LangtextE;
            for i:=1 to 10 do Analyse.VkPreis[i]:=Alt.VkPreis[i];
            Analyse.ProbenscheinMitSollwert:=Alt.ProbenscheinMitSollwert;
            Analyse.UntersuchungsDauer:=Alt.UntersuchungsDauer;
            Analyse.Unterauftrag:=Alt.Unterauftrag;
            Analyse.Akkreditiert:=Alt.Akkreditiert;
            Analyse.ProbenMenge:=Alt.ProbenMenge;
            Analyse.ErgebnisDarstellung:=Alt.ErgebnisDarstellung;
            Analyse.AdditionalInfo:=Alt.AdditionalInfo;
            Analyse.LaborGruppe:=Alt.LaborGruppe;
            Analyse.PreislisteSel:=Alt.PreislisteSel;
            Analyse.GueltigAb:=Alt.GueltigAb;
            Analyse.MaxRabatt:=Alt.MaxRabatt;
            for i:=1 to 3 do
              Analyse.Kostenstellen5[i].Kostenstelle:=Alt.Kostenstellen[i].Kostenstelle;
            for i:=1 to 3 do
              Analyse.Kostenstellen5[i].Anteil:=Alt.Kostenstellen[i].Anteil;
            Analyse.Unterauftragnehmer:=Alt.Unterauftragnehmer;

            Move(Alt.Einwaage,Analyse.Einwaage,Sizeof(Analyse.Einwaage));
            Move(Alt.Notizen,Analyse.Notizen,Sizeof(Analyse.Notizen));
            Analyse.AlteNummer:=Alt.Nummer;
            case Alt.StrukturArt of
             100 : st:='1';
             101 : st:='1.2.7';
             102 : st:='1.1.7';
             103 : st:='1.1.1';
             104 : st:='1.2.1';
             105 : st:='1.1';
             106 : st:='1.2.3';
             107 : st:='1.8';
             108 : st:='1.2.8';
             200 : st:='5';
             201 : st:='5';
             202 : st:='5';
             300 : st:='4';
             301 : st:='4';
             302 : st:='4';
             303 : st:='6';
            end;
            st:=GetStrukturKeyAusString(st);
            SetStr(st,Analyse.StrukturKey[1],Sizeof(Analyse.StrukturKey[1]));
            for i:=1 to 50 do
              begin
                Analyse.Teil[i].BezeichnungD:=Alt.Teil[i].BezeichnungD;
                Analyse.Teil[i].BezeichnungE:=Alt.Teil[i].BezeichnungE;
                Analyse.Teil[i].MinWertGruenV:=Alt.Teil[i].MinWertGruen;
                Analyse.Teil[i].MaxWertGruenV:=Alt.Teil[i].MaxWertGruen;
                Analyse.Teil[i].MinWertGelbV:=Alt.Teil[i].MinWertGelb;
                Analyse.Teil[i].MaxWertGelbV:=Alt.Teil[i].MaxWertGelb;
                Analyse.Teil[i].MaxWertNnV:=Alt.Teil[i].MaxWertNn;
                Analyse.Teil[i].MaxWertNbV:=Alt.Teil[i].MaxWertNb;
                Analyse.Teil[i].EinheitV:=Alt.Teil[i].Einheit;
                Analyse.Teil[i].dpV:=Alt.Nachkommastellen;
                st:=Alt.Teil[i].Formel;
                SetStr(st,Analyse.Teil[i].Formel,Sizeof(Analyse.Teil[i].Formel));
                st:=Alt.Teil[i].Methode;
                j:=Alt.Teil[i].Verfahren;
                Analyse.Teil[i].MethodeNr:=GetMethodeNr(j,st);
              end;

            i:=fFilesize(fAnalyseart);
            SaveAnalyseart(i,Analyse);
            z:=z+1;
          end;
    end;
  fs.Free;
  vStl.Free;
  zurInfo(Stri(z)+' Analysen wurden hinzugefügt.');
end;
procedure UebernehmenFix(Nr:integer; vz,fn,Name:string);
var i,j,sn : integer;
    st : ansistring;
    Stl : TStringlist;
    fs : TFilestream;
    Satz : ParaFixType;
begin
  Stl:=TStringlist.Create;
  if FileExists(vz+fn)
    then Stl.LoadFromFile(vz+fn);
  fs:=TFilestream.Create(NormDirVz+'DEFFP'+Stri(Nr)+'.DES',fmCreate or fmShareDenyNone);  //##
  Clear(Satz,Sizeof(Satz));
  SetStr(Name,Satz.TextD,Sizeof(Satz.TextD));
  fs.Size:=0;
  fs.Write(Satz,Sizeof(Satz));   // 1.Satz an Pos=0 ist die Kennung
  for j:=0 to Stl.Count-1 do
    begin
      st:=Stl[j];
      Satz.Nummer:=ValNr(st);
      i:=Pos('=',st);
      if i>0 then Delete(st,1,i);
      i:=Pos('|',st);
      if i=0 then i:=Length(st)+1;
      SetStr(Copy(st,1,i-1),Satz.TextD,Sizeof(Satz.TextD));
      SetStr(Copy(st,i+1,Length(st)),Satz.TextE,Sizeof(Satz.TextE));
      Delete(st,1,i);
      i:=Pos('|',st);
      if i>0 then Delete(st,1,i);
      Satz.Preis:=Val64(st);
      if Satz.Nummer>0
        then
          begin
            sn:=Satz.Nummer;
            SaveParaFix(sn,Satz,fs);
          end;
    end;
  fs.Free;
end;
procedure UebernehmenVar(Nr:integer; vz,fn,Name:string);
var i,j,sn : integer;
    st : ansistring;
    s1,s2,s3,s4 : string;
    Stl, Stl1 : TStringlist;                                                    //MD 26.02.2013
    fs : TFilestream;
    Satz : ParaVarType;
begin
  Stl:=TStringlist.Create;
  Stl1:= TStringList.Create;                                                    //MD 26.02.2013
  if FileExists(vz+fn)
    then Stl.LoadFromFile(vz+fn);
  fs:=TFilestream.Create(NormDirVz+'DEFVP'+Stri(Nr)+'.DES',fmCreate or fmShareDenyNone);  //##
  Clear(Satz,Sizeof(Satz));
  stl1.Add(Name);                                                               //MD 26.02.2013
  SetStlToBuffer(Satz.TextD,Sizeof(Satz.TextD),Stl);                            //MD 26.02.2013
  //SetStr(Name,Satz.TextD,Sizeof(Satz.TextD));
  fs.Size:=0;
  fs.Write(Satz,Sizeof(Satz));   // 1.Satz an Pos=0 ist die Kennung
  Stl1.Free;
  for j:=0 to Stl.Count-1 do
    begin
      st:=Stl[j];
      Satz.Nummer:=ValNr(st);
      i:=Pos('=',st);
      if i>0 then Delete(st,1,i);
      i:=Pos('|',st);
      if i=0 then i:=Length(st)+1;
      s1:=Copy(st,1,i-1);
      s2:=Copy(st,i+1,Length(st));
      if nr=2
        then
          begin
            i:=Pos('|',s2);
            if i=0 then i:=Length(s2)+1;
            s3:=Copy(s2,i+1,255);
            s2:=Copy(s2,1,i-1);
            i:=Pos('|',s3);
            if i=0 then i:=Length(s3)+1;
            s4:=Copy(s3,i+1,255);
            s3:=Copy(s3,1,i-1);
            s1:=Strip(s1);
            s2:=Strip(s2);
            s3:=Strip(s3);
            s4:=Strip(s4);
            // hier speziell für Pollen: 3+4+1 bzw 3+4+2   LateinEinzelname, LateinFamilie, DE oder EN
            if Length(s4)>0 then s3:=Strip(s3+', '+s4);
            if Length(s1)>0 then s1:=', '+s1;
            if Length(s2)>0 then s2:=', '+s2;
            s1:=s3+s1;
            s2:=s3+s2;
            // ende speziell für Pollen

            //if Length(s4)>0 then s3:=s3+', '+s4;
            //if Length(s3)>0 then if Copy(s3,1,1)<>',' then s3:=', '+s3;
            //s1:=s1+s3;
            //s2:=s2+s3;
          end;

      SetStr(s1,Satz.TextD,Sizeof(Satz.TextD));
      SetStr(s2,Satz.TextE,Sizeof(Satz.TextE));
      if Satz.Nummer>0
        then
          begin
            sn:=Satz.Nummer;
            SaveParaVar(sn,Satz,fs);
          end;
    end;
  fs.Free;
end;
procedure UebernehmenWert(Nr:integer; vz,fn,Name:string);
var i,j,sn : integer;
    st : ansistring;
    Stl : TStringlist;
    fs : TFilestream;
    Satz : ParaWerType;
begin
  Stl:=TStringlist.Create;
  if FileExists(vz+fn)
    then Stl.LoadFromFile(vz+fn);
  fs:=TFilestream.Create(NormDirVz+'DEFWP'+Stri(Nr)+'.DES',fmCreate or fmShareDenyNone);  //##
  Clear(Satz,Sizeof(Satz));
  SetStr(Name,Satz.TextD,Sizeof(Satz.TextD));
  fs.Size:=0;
  sn:=0;
  fs.Write(Satz,Sizeof(Satz));   // 1.Satz an Pos=0 ist die Kennung
  for j:=0 to Stl.Count-1 do
    begin
      st:=Stl[j];
      Satz.Nummer:=ValNr(st);
      i:=Pos('=',st);
      if i>0 then Delete(st,1,i);
      i:=Pos('|',st);
      if i=0 then i:=Length(st)+1;
      SetStr(Copy(st,1,i-1),Satz.TextD,Sizeof(Satz.TextD));
      SetStr(Copy(st,i+1,Length(st)),Satz.TextE,Sizeof(Satz.TextE));
      if Satz.Nummer>0
        then
          begin
            if nr in [1]// ,13,14]  erneute Übernahme 26.04.2011
              then sn:=sn+1
              else sn:=Satz.Nummer;
            SaveParaWer(sn,Satz,fs);
          end;
    end;
  fs.Free;
end;
procedure UebernehmenHilf(Nr:integer; vz,fn,Name:string);
var i,j,sn : integer;
    st : ansistring;
    Stl : TStringlist;
    fs : TFilestream;
    Satz : ZusatzTextType;
begin
  Stl:=TStringlist.Create;
  if FileExists(vz+fn)
    then Stl.LoadFromFile(vz+fn);
  fs:=TFilestream.Create(NormDirVz+'DEFZU'+Stri(Nr)+'.DES',fmCreate or fmShareDenyNone);  //##
  Clear(Satz,Sizeof(Satz));
  SetStr(Name,Satz.TextD,Sizeof(Satz.TextD));
  sn:=0;
  fs.Size:=0;
  fs.Write(Satz,Sizeof(Satz));   // 1.Satz an Pos=0 ist die Kennung
  for j:=0 to Stl.Count-1 do
    begin
      st:=Stl[j];
      Satz.Nummer:=ValNr(st);
      i:=Pos('=',st);
      if i>0 then Delete(st,1,i);
      i:=Pos('|',st);
      if i=0 then i:=Length(st)+1;
      SetStr(Copy(st,1,i-1),Satz.TextD,Sizeof(Satz.TextD));
      SetStr(Copy(st,i+1,Length(st)),Satz.TextE,Sizeof(Satz.TextE));
      if Nr=3
        then
          begin
            SetStr(st,Satz.TextD,Sizeof(Satz.TextD));
            SetStr(st,Satz.TextE,Sizeof(Satz.TextE));
          end;
      if Satz.Nummer>0
        then
          begin
            sn:=sn+1;
            SaveZusatz(sn,Satz,fs);
          end;
    end;
  fs.Free;
end;

procedure UebernehmenLand(Nr:integer; vz,fn,Name:string);
var j,sn : integer;
    st : ansistring;
    Stl : TStringlist;
    fs : TFilestream;
    Satz : ZusatzTextType;
begin
  Stl:=TStringlist.Create;
  if FileExists(vz+fn)
    then Stl.LoadFromFile(vz+fn);
  fs:=TFilestream.Create(NormDirVz+'DEFZU'+Stri(Nr)+'.DES',fmCreate or fmShareDenyNone);  //##
  Clear(Satz,Sizeof(Satz));
  SetStr(Name,Satz.TextD,Sizeof(Satz.TextD));
  sn:=0;
  fs.Size:=0;
  fs.Write(Satz,Sizeof(Satz));   // 1.Satz an Pos=0 ist die Kennung
  for j:=0 to Stl.Count-1 do
    begin
      st:=Stl[j];
      sn:=sn+1;
      Satz.Nummer:=sn;
      SetStr(st,Satz.TextD,Sizeof(Satz.TextD));
      SetStr(st,Satz.TextE,Sizeof(Satz.TextE));
      {i:=Pos('|',st);
      if i=0 then i:=Length(st)+1;
      SetStr(Copy(st,1,i-1),Satz.TextD,Sizeof(Satz.TextD));
      SetStr(Copy(st,i+1,Length(st)),Satz.TextE,Sizeof(Satz.TextE));}
      if Satz.Nummer>0
        then
          begin
            SaveZusatz(sn,Satz,fs);
          end;
    end;
  fs.Free;
end;

procedure AnalysenEinlesenTeil;
var i,z,von,bis,fAlt : integer;
    AnSatz : AnalyseType;
    fn : string;
begin
  fn:=InputBox('Analysen-Teil einlesen','Dateiname, aus dem gelesen wird:','');
  if Length(fn)=0 then exit;
  von:=ValNr(InputBox('Analysen-Teil einlesen','von Analysenart-Nr:',''));
  bis:=ValNr(InputBox('Analysen-Teil einlesen','bis Analysenart-Nr:',''));
  z:=0;
  fAssign(fAlt,fn,Sizeof(AnSatz));
  for i:=1 to fFilesize(fAlt)-1 do
    begin
      fSeek(falt,i);
      fRead(falt,AnSatz);
      if (AnSatz.Nummer>=von) and (AnSatz.Nummer<=bis)
        then
          begin
            fSeek(fAnalyseart,fFilesize(fAnalyseart));
            fWrite(fAnalyseart,AnSatz);
            z:=z+1;
          end;
    end;
  fUnassign(falt);
  ZurInfo(Stri(z)+' Analyenarten eingelesen.');
end;
procedure DeutschEnglisch;
var i,z1,z2 : integer;
    pf : ParaFixType;
    pv : ParaVarType;
    fs : TFilestream;
begin
  z1:=0; z2:=0;
  calls.OpenParaFix(9,fs);
  for i:=1 to (fs.Size div Sizeof(pf))-1 do
    begin
      LoadParaFix(i,pf,fs);
      if Length(Strip(pf.TextE))=0
        then begin pf.TextE:=pf.TextD; z1:=z1+1; end;
      SaveParaFix(i,pf,fs);
    end;
  fs.Free;
  calls.OpenParaVar(1,fs);
  for i:=1 to (fs.Size div Sizeof(pv))-1 do
    begin
      LoadParaVar(i,pv,fs);
      if Length(Strip(pv.TextE))=0
        then begin {pv.TextE:=pv.TextD;} z2:=z2+1; end;
      SaveParaVar(i,pv,fs);
    end;
  fs.Free;
  ZurInfo('Fertig. '+Stri(z1)+' fixe und '+Stri(z2)+' variable Parameter geändert.');
end;

procedure ReparaturProbenabschluss;
var sn : integer;
PiSatz: Probentype;
begin
  sn:=3407;
  calls.OpenArchiv(GetMJ(8,2011));
  LoadArProbe(sn,PiSatz);
  PiSatz.Abgeschlossen:=1;
  PiSatz.Gesamtergebnis:=2;
  SaveArProbe(sn,PiSatz);
end;
                                         {##}
procedure MaxRabattumsetzen;
var sn, nr :integer;
    AnSatz: AnalyseType;
    found : Boolean;

begin
  AnalyseVz.Firstint(nr,sn,found);
  while found do
        begin
          LoadAnalyseart(sn,AnSatz);
          With AnSatz do
            if Nummer > 0
              then
                begin
                 if MaxRabatt_ <> 0
                   then
                     begin
                        MaxRabatt := Vali(Strr(NRound(MaxRabatt_,0)));
                     end;
                end;
          AnalyseVz.NextInt(nr,sn,found);
        end;
end;

Procedure DoppeltePiKorrigieren;
var PiSatz : Probentype;
    PbSatz : PruefType;

Begin
  openArchiv(GetMJ(9,2012));
  loadARProbe(2808,PiSatz);
  if piSatz.Pilfd = 199
    then
      begin
        piSatz.PILfd := 300;
        SaveArProbe(2808,PiSatz);
      end
    else
      begin
        zurInfo('Satznummer falsch!');
        exit;
      end;

  LoadArPruef(8049,PBSatz);
  if PBSatz.PiLfd = 199
    then
      begin
        PBSatz.PiLfd := 300;
        fSeek(fArPruef,8049);
        fWrite(fArPruef,PBSatz);
      end
    else
      begin
        zurInfo('PB Satznummer falsch!');
        exit;
      end;
{
  LoadArPruef(1190,PBSatz);
  if PBSatz.PiLfd = 118
    then
      begin
        PBSatz.PiLfd := 500;
        fSeek(fArPruef,1190);
        fWrite(fArPruef,PBSatz);
      end
    else
      begin
        zurInfo('PB Satznummer falsch!');
        exit;
      end;

  LoadArPruef(1191,PBSatz);
  if PBSatz.PiLfd = 118
    then
      begin
        PBSatz.PiLfd := 500;
        fSeek(fArPruef,1191);
        fWrite(fArPruef,PBSatz);
      end
    else
      begin
        zurInfo('PB Satznummer falsch!');
        exit;
      end;
}
  ZurInfo('Bitte Monatsarchiv reorganisieren!');

end;

procedure ReparaturAm041012;
var sn : integer;
    PiSatz : ProbenType;
    PrSatz : PruefType;
begin
  OpenArchiv(GetMj(9,2012));
  // 1.Satz
  sn:=2253;
  LoadArProbe(sn,PiSatz);
  //if PiSatz.PILfd=0057 then PiSatz.PiLfd:=500;  // umsetzen
  PiSatz.PruefAuftrag[2].PaNr:=104389;
  SaveArProbe(sn,PiSatz);
  sn:=4222;
  fSeek(fArPruef,sn);
  fRead(fArPruef,PrSatz);
  PrSatz.PaNr:=104389;
  fSeek(fArPruef,sn);
  fWrite(fArPruef,PrSatz);

  // 2.Satz
  sn:=3099;
  LoadArProbe(sn,PiSatz);
  if PiSatz.PILfd=0057 then
  begin
    PiSatz.PiLfd:=500;  // umsetzen
    PiSatz.PruefAuftrag[2].PaNr:=104410;
    SaveArProbe(sn,PiSatz);
    sn:=9204;
    fSeek(fArPruef,sn);
    fRead(fArPruef,PrSatz);
    PrSatz.PaNr:=104410;
    PrSatz.PiLfd:=PiSatz.PiLfd;
    fSeek(fArPruef,sn);
    fWrite(fArPruef,PrSatz);
    sn:=9205;
    fSeek(fArPruef,sn);
    fRead(fArPruef,PrSatz);
    PrSatz.PaNr:=104410;
    PrSatz.PiLfd:=PiSatz.PiLfd;
    PrSatz.Analyseart:=13037031;
    fSeek(fArPruef,sn);
    fWrite(fArPruef,PrSatz);
  end;

  CloseArchiv;
end;

procedure ReparaturAm300113;
var sn : integer;
    PiSatz : ProbenType;
    PrSatz : PruefType;
begin
  OpenArchiv(GetMj(01,2013));
  // 1.Satz
  sn:=1291;
  LoadArProbe(sn,PiSatz);
  if PiSatz.PILfd=0087 then PiSatz.PiLfd:=500;  // umsetzen
  //PiSatz.PruefAuftrag[2].PaNr:=104389;
  SaveArProbe(sn,PiSatz);
  sn:=3706;
  fSeek(fArPruef,sn);
  fRead(fArPruef,PrSatz);
  PrSatz.PiLfd:=500;
  fSeek(fArPruef,sn);
  fWrite(fArPruef,PrSatz);
  sn:=3707;
  fSeek(fArPruef,sn);
  fRead(fArPruef,PrSatz);
  PrSatz.PiLfd:=500;
  fSeek(fArPruef,sn);
  fWrite(fArPruef,PrSatz);

  CloseArchiv;
end;

procedure RG_Email_Importieren;
var ar : array [1..30] of astring;
    stl: TStringList;
    st,sh: ansistring;
    j, k, sn:Integer;
    KuSatz: Kundentype;

    procedure Parsen(st:ansistring; var j:integer);
    var i : integer;
    begin
      for i:=1 to 30 do ar[i]:='';
      if Length(st)=0 then exit;
      j:= 1;
      if Pos(';',st) > 0
        then
          begin
            while Pos(';',st) > 0 do
              begin
                ar[j] := copy(st,1,Pos(';',st)-1);
                delete(st,1,Pos(';',st));
                j:= j + 1;
              end;
              ar[j]:= st;
          end
        else ar[j]:= st;
    end;

begin
  Stl:=TStringlist.Create;
  Stl.LoadfromFile(NormDirVz+'EXCEL\RG_Mails_final.csv');
  for j:=1 to Stl.Count-1 do
    begin
      st:=Stl[j];
      Parsen(st,k);
      sh:= ar[3];
      sn:= KundenNrVz.ReadInt(Vali(strip(ar[1])));
      Loadkunde(sn,KuSatz);
      //if strip(KuSatz.KKuerzel)<>strip(ar[2]) then ZurInfo('Falscher Kunde ' + Strip(Ar[1])+' '+Strip(Ar[2]));
      if Pos(',',sh)>0 then sh:= Replace(sh,',',';',[rfReplaceAll]);
      SetStr(sh,KuSatz.RGeMail,Sizeof(KuSatz.RGeMail));
      SaveKunde(sn,KuSatz);
    end;
  Stl.Free;
  zurinfo('fertig !');
end;

procedure ImportAnaFuerArg;
var fn, sh: Astring;
    AnaSatz: AnalyseType;
    z, i, Ananr, snr, fnr: integer;
    found : Boolean;
    MetStl: TStringList;
    MeSatz : MethodeType;
    LizNr: Integer;

    Procedure Anlegen(nr:Integer; var snr: Integer);
    begin
      AnalyseVz.FirstInt(nr,snr,found);
      while found do
        begin
          AnalyseVz.NextInt(nr,snr,found);
        end;
    end; {Anlegen}

    begin
  fn:='ANAHB.des';  // Defanaly.des in Ladis
  MetStl:= TStringList.Create;
  if Fileexists(fn)=false
    then begin ZurInfo(fn+' ex. nicht'); exit; end;
  //fs:=TFilestream.Create(fn,fmOpenRead or fmShareDenyNone);
  fassign(fnr,fn,sizeof(AnaSatz));
  z:=0;

  repeat
    Ananr:=Vali(InputBox('AnalyseArt importieren','Welche AnalyseArt importieren (8- Stellig/ Leer umzu beenden)?',''));
    if Ananr>0
      then
        begin
          z:= z + 1;
          found:= false;
          for snr := 1 to ffilesize(fnr)- 1 do
            begin
              fseek(fnr,snr);
              fread(fnr,AnaSatz);
              if Anasatz.Nummer = Ananr then found:= true;
              if found
                then
                  begin
                    for I := 1 to AnaSatz.AnzahlWerte do
                      begin
                        if anaSatz.Teil[i].FixListeNr > 0
                          then
                            begin
                              //FixeParameterlisten
                              sh:= stri(AnaSatz.Teil[i].MethodeNr);
                              if AnaSatz.Teil[i].MethodeNr > 0 then
                                 if MetStl.IndexOf(sh)<0
                                  then MetStl.Add(sh);
                              sh:= stri(AnaSatz.Teil[i].AltMethodeNr);
                              if AnaSatz.Teil[i].AltMethodeNr > 0 then
                                 if MetStl.IndexOf(sh)<0
                                  then MetStl.Add(sh);
                            end
                          else
                            if Anasatz.Teil[i].VarListeNr > 0
                              then
                                begin
                                  // VarParameterlisten
                                  sh:= stri(AnaSatz.Teil[i].MethodeNr);
                                  if AnaSatz.Teil[i].MethodeNr > 0 then
                                    if MetStl.IndexOf(sh)<0
                                     then MetStl.Add(sh);
                                  sh:= stri(AnaSatz.Teil[i].AltMethodeNr);
                                  if AnaSatz.Teil[i].AltMethodeNr > 0 then
                                    if MetStl.IndexOf(sh)<0
                                      then MetStl.Add(sh);
                                end
                              else
                                if AnaSatz.Teil[i].WerListeNr>0
                                  then
                                    begin
                                      //WerteListen
                                      sh:= stri(AnaSatz.Teil[i].MethodeNr);
                                      if AnaSatz.Teil[i].MethodeNr > 0 then
                                        if MetStl.IndexOf(sh)<0
                                         then MetStl.Add(sh);
                                      sh:= stri(AnaSatz.Teil[i].AltMethodeNr);
                                      if AnaSatz.Teil[i].AltMethodeNr > 0 then
                                        if MetStl.IndexOf(sh)<0
                                          then MetStl.Add(sh);
                                    end
                                  else
                                    begin
                                      //"normale Analyse"
                                      sh:= stri(AnaSatz.Teil[i].MethodeNr);
                                      if AnaSatz.Teil[i].MethodeNr > 0 then
                                        if MetStl.IndexOf(sh)<0
                                         then MetStl.Add(sh);
                                      sh:= stri(AnaSatz.Teil[i].AltMethodeNr);
                                      if AnaSatz.Teil[i].AltMethodeNr > 0 then
                                        if MetStl.IndexOf(sh)<0
                                          then MetStl.Add(sh);
                                    end;
                      end;
                    Sh:=copy(Stri(AnaSatz.Nummer),2,6);
                    LizNr :=  ValNr(LizPrgNummer);
                    if LizNr = 9999 then LizNr:= 11011;
                    sh:= Strip(stri(LizNr-11000))+sh+'0';
                    AnaSatz.Nummer:= Vali(sh);
                    if AnalyseVz.ReadInt(AnaSatz.Nummer)>0
                      then   //  ex. bereits
                      else
                        begin
                          fSeek(fAnalyseart,fFilesize(fAnalyseart));
                          fWrite(fAnalyseart,AnaSatz);
                        end;
                  end;
              if found then break;
            end;
        end;
until Ananr=0;
//Methodenimport
//Folgende Methoden stammen aus Fixlisten
MetStl.Add('295');
MetStl.Add('395');
MetStl.Add('465');
MetStl.Add('466');
MetStl.Add('467');
MetStl.Add('471');
for snr := 1 to fFilesize(fMethode)-1 do
  begin
    LoadMethode(snr,MeSatz);
    if MeSatz.Nummer > 0
      then
        begin
          Sh:= stri(MeSatz.Nummer);
          if MetStl.IndexOf(sh)<0
          then
            begin
              //MethodeNrVz.DeleteInt(MeSatz.Nummer,snr);
              //MethodeSuVz.DeleteStr(MeSatz.Bezeichnung,snr);
              DeleteDatenSatz(fMethode,snr);
            end;
        end;
  end;

MetStl.Free;
ZurInfo('Es wurden '+Stri(z)+' Analysearten importiert!');
funassign(fnr);
end; {ImportAnaFuerArg}

//MD 17.07.2013 Beginn
Procedure PBSprache_setzen;
var mj, VonMon, BisMon, sn : Integer;
    Pisatz : ProbenType;
    found : Boolean;
    st : AnsiString;
Begin {PBSprache_setzen}
  //zuerst die Archive
  VonMon:=GetMJ(5,2011);                                                    //MD 29.12.2011 Komplettes Archiv durchsuchen
  BisMon:=GetMjAusDat(Datumvali(Datum));
  if BisMon>GetMJ(12,2050) then BisMon:=GetMJ(12,2050);

  for mj:=VonMon to BisMon do
    if ArchivExists(mj)
      then
        begin
          OpenArchiv(mj);
          ArProbPiVz.FirstStr(st,sn,found);
          while found do
            begin
              LoadArProbe(sn,PiSatz);
              With PiSatz do
                if PiDat > 0
                  then
                    begin
                      PBSprache := 2;
                      SaveArProbe(sn,PiSatz);
                    end;
              ArProbPiVz.NextStr(st,sn,found);
            end;
        end;
//Aktuelles Archiv
    OpenArchiv(0);
    ProbPiVz.FirstStr(st,sn,found);
    while found do
      begin
        LoadProbe(sn,PiSatz);
        With PiSatz do
          if PiDat > 0
            then
              begin
                PBSprache := 2;
                SaveProbe(sn,PiSatz);
              end;
        ProbPiVz.NextStr(st,sn,found);
      end;
END; {PBSprache_setzen}
//MD 17.07.2013 Ende

//MD 02.08.2013 Beginn
procedure PB_Email_Importieren;
var ar : array [1..30] of astring;
    stl: TStringList;
    st,sh,sth: ansistring;
    j, k, sn, nr:Integer;
    KuSatz: Kundentype;
    found: Boolean;

    procedure Parsen(st:ansistring; var j:integer);
    var i : integer;
    begin
      for i:=1 to 30 do ar[i]:='';
      if Length(st)=0 then exit;
      j:= 1;
      if Pos(';',st) > 0
        then
          begin
            while Pos(';',st) > 0 do
              begin
                ar[j] := copy(st,1,Pos(';',st)-1);
                delete(st,1,Pos(';',st));
                j:= j + 1;
              end;
              ar[j]:= st;
          end
        else ar[j]:= st;
    end;

begin {PB_Email_Importieren}
//Zunächjst das PB-Email-Adressenfeld bei allen Kunden löschen
  KundennrVz.Firstint(nr,sn,found);
  while found do
    begin
      Loadkunde(sn,KuSatz);
      clear(KuSatz.BerichtPdfEmail,SizeOf(kuSatz.BerichtPdfEmail));
      SaveKunde(sn,KuSatz);
      KundenNrVz.NextInt(nr,sn,found);
    end;

  Stl:=TStringlist.Create;
  Stl.LoadfromFile(NormDirVz+'EXCEL\PB-Adressen.csv');
  for j:=1 to Stl.Count-1 do
    begin
      st:=Stl[j];
      Parsen(st,k);
      sh:= ar[2];
      sn:= KundenNrVz.ReadInt(Vali(strip(ar[1])));
      if sn > 0 then
        begin
          Loadkunde(sn,KuSatz);
          sth:=strip(KuSatz.BerichtPdfEmail);
          if length(sth) > 2 then
            Begin
              sh:= sth+';'+ Strip(ar[2])
            End
          else
            Begin
              sh:= Strip(ar[2]);
            End;
          SetStr(sh,KuSatz.BerichtPdfEmail,Sizeof(KuSatz.BerichtPdfEmail));
          SaveKunde(sn,KuSatz);
        end
      else ZurInfo('Kunde ' + Strip(ar[1]) + ' nicht gefunden!');
    end;
  Stl.Free;
  zurinfo('fertig !');
end; {PB_Email_Importieren}
//MD 02.08.2013 Ende

//MD 12.09.2013 Ende
procedure KundenDatenfelder_initialisieren;
var nr, sn :Integer;
    KuSatz: Kundentype;
    found: Boolean;

begin {KundenDatenfelder_initialisieren}
//Zunächjst das PB-Email-Adressenfeld bei allen Kunden löschen
  KundennrVz.Firstint(nr,sn,found);
  while found do
    begin
      Loadkunde(sn,KuSatz);
      clear(KuSatz.FTPVerz,SizeOf(kuSatz.FTPVerz));
      clear(KuSatz.Felder_geaendert,SizeOf(kuSatz.Felder_geaendert));
      SaveKunde(sn,KuSatz);
      KundenNrVz.NextInt(nr,sn,found);
    end;

end; {KundenDatenfelder_initialisieren}
//MD 12.09.2013 Ende

//MD 01.12.2013 Beginn
procedure Mvz2Test;
var i,control,maxcount : integer;
    st : astring;
    Mvz : TMVerzS;
    Stl : TStringlist;
    Info : TInfoTextanzeige;
begin {Mvz2Test}
  WinClr('Test der Netzwerk-Funktionen');
  WinSet('Dieser Test belegt ein Test-Verzeichnis zunächst mit einer Anzahl Datensätze');
  WinSet('und schreibt anschließend einige Datensätze hinein und löscht sie wieder heraus.');
  WinSet('Sie sollten mehrere Rechner gleichzeitig mit dieser Funktion starten,');
  WinSet('damit ein konkurrierender Datenbank-Zugriff ausgetestet werden kann.');
  WinSet('Lassen Sie die beteiligten Rechner einzeln bis zum ersten Zwischenstopp laufen');
  WinSet('und lassen Sie dann alle Rechner quasi gleichzeitig für den Test weiterlaufen.');
  WinSet('Der Test dauert je nach Netzwerk-Geschwindigkeit und Anzahl gleichzeitig');
  WinSet('arbeitender Rechner unterschiedlich lange und kann nicht abgebrochen werden.');
  WinSet('Sie sollten also etwas Zeit haben und den Test evtl. mit unterschiedlichen PCs');
  WinSet('wiederholen.');
  WinSet('Wenn Fehler auftreten, dann darf der Server nicht für den Betrieb von Netzwerk-');
  WinSet('Programmen verwendet werden. Wenn kein Fehler auftritt, dann ist alles ok.');
  WinSet('Möchten Sie mit dem Test beginnen?');
  WinShowIcon(1,3,control);
  if control<>0 then exit;
  maxcount:=100;
  Mvz:=TMVerzS.Create;
  Mvz.Assign(NormDirVz+'Test.ves',20,1);
  i:=100000;
  if Mvz.Anzahl<i
    then
      begin
        Application.CreateForm(TInfoTextanzeige,Info);
        Info.SetMax(i-Mvz.Anzahl,'zunächst wird eine Grundmenge in das Verzeichnis geschrieben');
        Mvz.Lock;
        for i:=Mvz.Anzahl to 10000-1 do
        //while Mvz.Anzahl<10000 do
          begin
            Info.Up;
            Mvz.InsertStrTemp(Stri(1000000+i),i);
          end;
        Mvz.Save;
        Mvz.UnLock;
        Info.Free;
      end;
  ZurInfo('Dateigröße ist jetzt '+Stri(Mvz.Anzahl));
  Stl:=TStringlist.Create;
  Randomize;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(maxcount*2,'Schlüssel Schreib/Lese/Lösch-Versuche');
  for i:=0 to 100 do
    begin
      Info.Up;
      st:=Stri(PCnr)+'-A'+Strr(Random(50000));
      Stl.Add(st);
      Mvz.InsertStr(st,i+PcNr*10000);
    end;
  for i:=0 to 100 do
    begin
      Info.Up;
      st:=Ansistring(Stl[i]);
      Mvz.DeleteStr(st,i+PcNr*10000);
    end;
  Info.Free;
  ZurInfo('Test beendet');
end; {Mvz2Test}
//MD 01.12.2013 Ende

//MD 12.12.2013 Beginn
procedure InsertTest;
var i,control,maxcount,mx,fnr,Error : integer;
    Satz : record Nr,Pc: integer; Reserve:array [9..1000] of byte; end;
    Stl : TStringlist;
    Info : TInfoTextanzeige;
begin {InsertTest}
  WinClr('Test der Netzwerk-Funktionen');
  WinSet('Dieser Test belegt eine Test-Datei zunächst mit einer Anzahl Datensätze');
  WinSet('und schreibt anschließend einige Datensätze hinein und löscht sie wieder heraus.');
  WinSet('Sie sollten mehrere Rechner gleichzeitig mit dieser Funktion starten,');
  WinSet('damit ein konkurrierender Datei-Zugriff ausgetestet werden kann.');
  WinSet('Lassen Sie die beteiligten Rechner einzeln bis zum ersten Zwischenstopp laufen');
  WinSet('und lassen Sie dann alle Rechner quasi gleichzeitig für den Test weiterlaufen.');
  WinSet('Der Test dauert je nach Netzwerk-Geschwindigkeit und Anzahl gleichzeitig');
  WinSet('arbeitender Rechner unterschiedlich lange und kann nicht abgebrochen werden.');
  WinSet('Sie sollten also etwas Zeit haben und den Test evtl. mit unterschiedlichen PCs');
  WinSet('wiederholen.');
  WinSet('Wenn Fehler auftreten, dann darf der Server nicht für den Betrieb von Netzwerk-');
  WinSet('Programmen verwendet werden. Wenn kein Fehler auftritt, dann ist alles ok.');
  WinSet('Möchten Sie mit dem Test beginnen?');
  WinShowIcon(1,3,control);
  if control<>0 then exit;
  maxcount:=2000;
  fAssign(fnr,NormDirVz+'Test.des',Sizeof(Satz));
  Clear(Satz,Sizeof(Satz));
  if fFilesize(fnr)=0 then fWrite(fnr,Satz);
  i:=10000;
  mx:=fFilesize(fnr);
  if mx<i
    then
      begin
        Clear(Satz,Sizeof(Satz));
        Application.CreateForm(TInfoTextanzeige,Info);
        Info.SetMax(i-mx,'zunächst wird eine Grundmenge in die Datei geschrieben');
        fTruncate(fnr,1);
        for i:=1 to 10000 do
          begin
            Info.Up;
            Satz.Nr:=i;
            InsertIntegerSatz(fnr,i,snr);
            WriteDatenSatz(fnr,i,Satz);
          end;
        Info.Free;
      end;
  fSeek(fnr,0);
  fRead(fnr,Satz);
  ZurInfo('Dateigröße ist jetzt '+Stri(fFileSize(fnr))+'. Kennzeichen(0) ist '+Stri(Satz.Pc));
  Stl:=TStringlist.Create;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(maxcount*2,'Datensätze einfügen und löschen');
  Clear(Satz,Sizeof(Satz));
  for i:=1 to maxcount do
    begin
      Info.Up;
      Satz.Nr:=i;
      Satz.Pc:=PcNr;
      InsertIntegerSatz(fnr,Satz.Nr,snr);
      Stl.Add(Stri(snr));
      WriteDatenSatz(fnr,snr,Satz);
    end;
  //zurinfo('Zwischenstopp: size='+stri(fFilesize(fnr)));
  for i:=0 to Stl.Count-1 do
    begin
      Info.Up;
      snr:=Vali(Stl[i]);
      DeleteDatensatz(fnr,snr);
    end;
  fSeek(fnr,0);
  fRead(fnr,Satz);
  fUnassign(fnr);
  Info.Free;
  Stl.Free;
  WinClr('Test im Netzwerk');
  WinSet('Test beendet. Kennzeichen(0) ist '+Stri(Satz.Pc));
  WinSet('Soll jetzt auf fehlerfreie Datensätze geprüft werden?');
  WinShowIcon(3,3,control);
  if control<>0 then exit;  // alle anderen PCs
  Error:=0; mx:=0;
  fAssign(fnr,NormDirVz+'Test.des',Sizeof(Satz));
  for i:=1 to 10000 do
    begin
      ReadDatenSatz(fnr,i,Satz);
      if Satz.Nr<>i then Error:=Error or 1;
    end;
  for i:=10001 to fFilesize(fnr)-1 do
    begin
      ReadDatenSatz(fnr,i,Satz);
      if Satz.Nr<>0 then Error:=Error or 2;
      if Satz.Pc=0 then mx:=mx+1; // es darf nur einen einzigen Nullsatz geben!
    end;
  if mx<>1 then Error:=Error or 4;
  fUnassign(fnr);
  WinClr('Test im Netzwerk');
  WinSet('Prüfung beendet.');
  if Error=0 then WinSet('Die Datei ist fehlerfrei.');
  if (Error and 1)>0 then WinSet('Im Anfangsbereich ist ein Fehler!');
  if (Error and 2)>0 then WinSet('Im Leerbereich ist ein Datensatz nicht gelöscht worden!');
  if mx<>1 then WinSet('Im Leerbereich stehen '+Stri(mx)+' Leerzeiger auf Null!');
  WinShowIcon(0,1,control);
end; {InsertTest}
//MD 12.12.2013 Ende

begin
  //DeutschEnglisch;
  //UebernehmenVar(2,NormDirvz+'Listen\Parameterlisten variabel\','Pollen.txt','Pollen');
  //UebernehmenFix(9,NormDirvz+'Listen\Parameterlisten variabel\','Pestizid.txt','Pestizide');
  //AnalysenEinlesenTeil;
  //UebernehmenWert(13,NormDirvz+'Listen\Parameterlisten Wert\','Sensorik Honig neu.txt','Sensorik Honig');
  //UebernehmenWert(14,NormDirvz+'Listen\Parameterlisten Wert\','Sensorik Frucht neu.txt','Sensorik Frucht');
  {
  UebernehmenFix(1,NormDirvz+'Listen\Parameterlisten fest\','Allergen.txt','Allergene');
  UebernehmenFix(2,NormDirvz+'Listen\Parameterlisten fest\','Allerpcr.txt','Allergene PCR');
  UebernehmenFix(3,NormDirvz+'Listen\Parameterlisten fest\','Flavon.txt','Flavonoide');
  UebernehmenFix(4,NormDirvz+'Listen\Parameterlisten fest\','Metalle.txt','Metalle');
  UebernehmenFix(5,NormDirvz+'Listen\Parameterlisten fest\','Metalli.txt','Metalle Linden');
  UebernehmenFix(6,NormDirvz+'Listen\Parameterlisten fest\','Mineral.txt','Mineralien');
  UebernehmenFix(7,NormDirvz+'Listen\Parameterlisten fest\','Ruecksta.txt','Rückstände');
  UebernehmenFix(8,NormDirvz+'Listen\Parameterlisten fest\','Vitamin.txt','Vitamine');

  UebernehmenVar(1,NormDirvz+'Listen\Parameterlisten variabel\','Pestizid.txt','Pestizide');
  UebernehmenVar(2,NormDirvz+'Listen\Parameterlisten variabel\','Pollen.txt','Pollen');

  UebernehmenWert(1,NormDirvz+'Listen\Parameterlisten Wert\','FarbenD.txt','Farben');
  UebernehmenWert(2,NormDirvz+'Listen\Parameterlisten Wert\','GrFarben.txt','GR Farben');
  UebernehmenWert(3,NormDirvz+'Listen\Parameterlisten Wert\','GrGeruch.txt','GR Geruch');
  UebernehmenWert(4,NormDirvz+'Listen\Parameterlisten Wert\','GrGesmak.txt','GR Geschmack');
  UebernehmenWert(5,NormDirvz+'Listen\Parameterlisten Wert\','PoFarben.txt','Polle Farben');
  UebernehmenWert(6,NormDirvz+'Listen\Parameterlisten Wert\','PoGeruch.txt','Polle Geruch');
  UebernehmenWert(7,NormDirvz+'Listen\Parameterlisten Wert\','PoGesmak.txt','Polle Geschmack');
  UebernehmenWert(8,NormDirvz+'Listen\Parameterlisten Wert\','PoHefe.txt','Polle Hefegehalt');
  UebernehmenWert(9,NormDirvz+'Listen\Parameterlisten Wert\','PoKonsis.txt','Polle Konsistenz');
  UebernehmenWert(10,NormDirvz+'Listen\Parameterlisten Wert\','PoSonst.txt','Polle Sonstiges');
  UebernehmenWert(11,NormDirvz+'Listen\Parameterlisten Wert\','PoStaerk.txt','Polle Stärke');
  UebernehmenWert(12,NormDirvz+'Listen\Parameterlisten Wert\','PoTauele.txt','Polle Tauelemente');
  UebernehmenWert(13,NormDirvz+'Listen\Parameterlisten Wert\','Sensorik.txt','Sensorik');
  UebernehmenWert(14,NormDirvz+'Listen\Parameterlisten Wert\','Sensor1.txt','Sensorik (altern.)');
  UebernehmenWert(15,NormDirvz+'Listen\Parameterlisten Wert\','Sorten.txt','Sorten');

  UebernehmenHilf(1,NormDirvz+'Listen\Hilfslisten\','Laraum.txt','Lagerräume');
  UebernehmenHilf(3,NormDirvz+'Listen\Hilfslisten\','Labor.txt','Laborbereiche');
  UebernehmenLand(5,NormDirvz+'Listen\Hilfslisten\','Land.txt','Herkunftsländer');
  {}
  //UebernehmenHilf(3,NormDirvz+'Listen\Hilfslisten\','Labor.txt','Laborbereiche');
  //UebernehmenVar(1,NormDirvz+'Listen\Parameterlisten variabel\','Pestizid.txt','Pestizide');
  //UebernehmenVar(2,NormDirvz+'Listen\Parameterlisten variabel\','Pollen.txt','Pollen');

  //AnalysenEinlesen;
  //UnterschriftVerschluesseln;
  //PaNrAufbauen;
  //KundenNummernUmsetzen;  // nur zur Inbetriebnahme des Programms in 1/2003
  //DruckeBildText;
  //RG_Email_Importieren;
  //ImportAnaFuerArg;
  //PBSprache_setzen                                                            //MD 17.07.2013
  //PB_Email_Importieren;                                                       //MD 02.08.2013
  //KundenDatenfelder_initialisieren;                                             //MD 12.09.2013
  if (Vali(LizPrgnummer)<>9999) then exit;                                      //MD 07.05.2012
  //InsertTest;
  //MVz2Test;
  FTP_Hochladen;
  //AllesExportieren;
  //paraturAm300113;
  //ReparaturAm041012
  //DoppeltePiKorrigieren
  //maxRabattUmsetzen;
  //ReparaturProbenabschluss;
  //PANrFestEintragen;
  // AufbauSprache; erledigt am 18.12.2010
  //AutoTranslate;
  //TestVerschluesselung;

  //GoebberAnalysearten;
  //Schrifttest;

  //PollenErweitern;
  {trace('aktive Komponenten:');
  for i:=0 to Application.ComponentCount-1 do
    begin
      trace(Application.Components[i].Name);
    end;
  exit;}
  //exitwindows(0,0);  // startet Windows mit Anmeldung neu
end;

procedure TMain.FormShow(Sender: TObject);
begin
  if VorzeitigerAbbruch then exit;
  JobList[0].Focus:=SetFocus;

  PostMessage(Handle,cOnAfterShow,0,0);

  // MS: 29.01.2018 Laborliste >>>
  mnLaborliste.Visible := CheckZugriff(266);
  // <<< MS: 29.01.2018

end;
//MD 05.10.2011 Beginn
procedure TMain.GVOAnalysenimZeitraum1Click(Sender: TObject);
var Prg : TAuswertFrage;
    ListNr : integer;
begin
  if CheckZugriffT(117)=false then exit;
  ListNr:=9;
  Application.CreateForm(TAuswertFrage,Prg);
  Prg.Init(ListNr);
end;
//MD 05.10.2011 Ende

procedure TMain.VerwKundenClick(Sender: TObject);
var Prg : TKundenAuswahl;
begin
  if CheckZugriffT(20)=false then exit;
  Application.CreateForm(TKundenAuswahl,Prg);
  Prg.Run;
end;

procedure TMain.VerknuepfungErstellenClick(Sender: TObject);
var control : integer;
  procedure Verknuepfung;
      var i : integer;
          st,sh,Params,Pfad : String;
          ShortCut : IUnknown;
          SLink : IShellLink;
          PFile : IPersistFile;
          pc : PChar;
          pwc : PWChar;
          pit : PItemIdList;
      begin
        New(pit);
        getmem(pc,200);
        getmem(pwc,200);
        ShortCut:=CreateComObject(CLSID_ShellLink);
        SLink:=ShortCut As IShellLink;
        PFile:=ShortCut As IPersistFile;

        sh:=gx('142:Labor-Daten Info-System.lnk');
        st:=ups(ExpandFileName(ParamStr(0)));
        Pfad:=ExtractFilePath(st);
        Params:='';
        for i:=1 to Paramcount do Params:=Params+ParamStr(i)+' ';
        //if Pos('/PCNR=',Ups(Params))=0
        //  then Params:=Params+'/PCNR='+Stri(PcNr)+' '; // Aufruf mit fester PCNr
        SLink.SetArguments(PChar(Params));      // weitere Aufrufparameter
        SLink.SetPath(PChar(st));               // Pfad+Programm der Installation
        SLink.SetWorkingDirectory(PChar(Pfad)); // Pfadname der Installation
        SLink.SetIconLocation(PChar(st),0);     // ICON steht in ...
        SLink.SetShowCmd(SW_Normal);            // im Fenstermodus aufrufen

        shGetSpecialFolderLocation(0,CSIDL_DESKTOPDIRECTORY,pit);
        shGetPathFromIdList(pit,pc);
        st:=String(pc);        // enthält den Wert: c:\windows\desktop
        StringToWideChar(st+'\'+sh,pwc,200);    // Namen vorbereiten
        PFile.Save(pwc,false);                  // und abspeichern

        shGetSpecialFolderLocation(0,CSIDL_PROGRAMS,pit);
        shGetPathFromIdList(pit,pc);
        st:=String(pc);      // enthält den Wert: c:\windows\Startmenü\Programme
        StringToWideChar(st+'\'+sh,pwc,200);
        PFile.Save(pwc,false);

        Dispose(pc);
        Dispose(pwc);
      end;
begin
  WinClr(gx('143:Verknüpfung erstellen'));
  WinSet(gx('144:Mit dieser Funktion wird eine Verknüpfung unter "Start" und auf'));
  WinSet(gx('145:dem Desktop erstellt. Diese können Sie zum Programmstart nutzen.'));
  WinShowIcon(1,3,control);
  if control=0
    then Verknuepfung;
end;


procedure TMain.VersanddatunSetzen(Sender: TObject);
begin
   if CheckZugriffT(61)=false then exit;
   calls.PIperScannersuchen(Sender);
end;

procedure TMain.Versandliste1Click(Sender: TObject);
var Prg : TAuswertFrage;
begin
  Application.CreateForm(TAuswertFrage,Prg);
  Prg.Init(10);
end;

procedure TMain.Informationen1Click(Sender: TObject);
var Prg : TInfoAuswahl;
begin
  Application.CreateForm(TInfoAuswahl,Prg);
  Prg.Run;
end;

procedure TMain.InfosfreinenKundenoffengeradefertig1Click(Sender: TObject);
var Prg : TAuswertFrage;
begin
  Application.CreateForm(TAuswertFrage,Prg);
//  if (ValNr(MerkNode.Text)>0) and (Integer(MerkNode.Data)<0)
//    then Prg.KuNr.Text:=MerkNode.Text;
  Prg.Init(11);
end;

procedure TMain.DefAnalyseartClick(Sender: TObject);
var Prg : TDefAnalyseAuswahl;
begin
  if CheckZugriffT(10)=false then exit;
  Application.CreateForm(TDefAnalyseAuswahl,Prg);
  Prg.Run;
end;

//XF 16.06.2014 Beginn
procedure TMain.Proben1Click(Sender: TObject);
begin
  if (CheckZugriffT(84)=false)
  then exit;

  TPruefBrow.StaticShow;
end;

procedure TMain.ProbenbegleitscheinInLabor1Click(Sender: TObject);
var Prg : TAuswertFrage;
begin
  if CheckZugriffT(79)=false then exit;
  Application.CreateForm(TAuswertFrage,Prg);
  Prg.Init(14);
end;

procedure TMain.Pruefberichtegenehmingen1Click(Sender: TObject);
var st:String;
  PSatz : PruefType;
  Prg : TAuswertFrage;
begin {Pruefberichtegenehmingen1Click}
  if CheckZugriffT(78)=false then exit;
  Application.CreateForm(TAuswertFrage,Prg);
  Prg.Init(15);
  {
  repeat
    st:='';
    st:=Strip(InputBox(sx1(gx('2689:%1 per Scanner aufrufen'),cxPB),sx1(gx('2690:Bitte die %1-Nummer abscannen:'),cxPB),''));
    if Length(st)>0
     then
     begin
      if Length(st)=13
        then Delete(st,1,1);
      if Length(st)=11
        then st:=st+'0'; // manuelle Eingabe (11 Zeichen, ohne Prüfziffer)
      if Length(st)=12
       then
        begin
          if Lefts(st,1)='2'  // Kennzeichen für PB
            then
              begin
                st:=Copy(st,2,10);
//                StartPbeingabe(st);
                st:='';
              end
        end
     end;
  until Length(st)=0;
  }
end;
//XF 16.06.2014 Ende

//XF 25.08.2014 Beginn
procedure TMain.PIInAusLabImport1Click(Sender:TObject);
var
  Path    : String;
  PathR   : String;
  SR      : TSearchRec;
  DirList : TStrings;
  Stl     : TStringlist;
  i       : integer;
  delFil  : integer;
  curLin  : string;
  tmpPI   : string;
  tmpTst  : string;
  tmpDat  : string;
  tmpTim  : string;
  tmpIO   : string;
  tmpLbnt : string; // Laborant user
  st      : string;
  j       : Integer;
  nr, lfd : Integer;
  //
  PIAntStatus: Integer;
  //
    Procedure SetProbBeglIOLabor(ST, pTst, pDat, pTim, pIO, pLbnt:String);
    var sn, snProbe, iZeileNum: Integer;
        Data: Probentype;
        PSatz : PruefType;
        tag,mon,jahr : word;
        hour,minute,sec,msec : word;
        stDate,tiTime : string;
        doSave: boolean;
        NetJobNr : integer;
    begin {SetProbBeglLabor}
      trace('SetProbBeglIOLabor - Enter');
      trace('SetProbBeglIOLabor - ' + DirList[i]);

      if Length(Strip(ST))=0
      then begin
        trace('SetProbBeglIOLabor - Length(Strip(ST))=0');
        trace('SetProbBeglIOLabor - Leave' + #13#10);
        exit;
      end;

      snProbe:=ProbPiVz.ReadStr(st);  // 10-stell. PI-Schlüssel
      if snProbe>0 then
      begin
        LoadProbe(snProbe,Data);
        iZeileNum := Vali(pTst);
        sn:=PruefVZ.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd, iZeileNum));
        if sn<>0 then   // Prüflesen zur Fehleranalyse
        begin
          GetPruefung(Data.PIDat, Data.PILfd, Vali(pTst), PSatz);
          NetJobNr:=99; // sollte definiert sein 09.01.2016 ES
          //
          if NetLock(fPruef,sn,NetJobNr) then
          begin
            { TODO : Hier "try..finally NetUnLock(fPruef,sn,NetJobNr) end" einbauen ? }
            //PIAntStatus := PSatz.PiInLabor.Status;
            if ((pIO='FRG') or (pIO='FRN')) then // FRG=Freigegeben; FRN=Nicht Freigeg.
            begin
              PIAntStatus := PSatz.PBGenehmigung.Genehmigt;
              if (pIO='FRG') then
              begin
                PSatz.PBGenehmigung.Genehmigt := 1;  // FRG=Freigegeben
              end
              else
              begin
                PSatz.PBGenehmigung.Genehmigt := 0;  // FRN=Nicht Freigeg
              end;
            end
            else
            begin
              PIAntStatus := PSatz.PiInLabor.Status;
              if pIO='OUT' then
              begin
                PSatz.PiInLabor.Status := 2;   // Out aus Labor
              end
              else
              begin
                PSatz.PiInLabor.Status := 1;   // Ins Labor
              end;
            end;
            //
            stDate:= Copy(pDat, 7, 2)+'.'+Copy(pDat, 5, 2)+'.'+Copy(pDat, 1, 4);
            tiTime:=Copy(pTim, 1, 2)+':'+Copy(pTim, 3, 2);
            //
            trace(Format('SetProbBeglIOLabor - PSatz.PBGenehmigung.Genehmigt = %d',[PSatz.PBGenehmigung.Genehmigt]));
            trace(Format('SetProbBeglIOLabor - PSatz.PiInLabor.Status = %d',[PSatz.PiInLabor.Status]));
            trace(Format('SetProbBeglIOLabor - pIO = %s',[pIO]));
            doSave := false;
            if ((pIO='FRG') or (pIO='FRN')) then // FRG=Freigegeben; FRN=Nicht Freigeg.
            begin
              case PSatz.PBGenehmigung.Genehmigt of
                0: begin
                    if PIAntStatus = 1 then
                    begin
                      PSatz.PBGenehmigung.Wer  := 0;
                      PSatz.PBGenehmigung.Dat  := 0;
                      PSatz.PBGenehmigung.Zeit := 0;
                      doSave := true;
                    end;
                  end;
                1:
                  begin
                    if PIAntStatus = 0 then
                    begin
                      PSatz.PBGenehmigung.Wer  := Vali(pLbnt);
                      PSatz.PBGenehmigung.Dat  := DatumVali(FormDatum(stDate));
                      PSatz.PBGenehmigung.Zeit := ZeitVali(FormDatum(tiTime));
                      doSave := true;
                    end;
                  end;
              end;
            end
            else
            begin
              case PSatz.PiInLabor.Status of
                0: begin
                    PSatz.PiInLabor.WerIn  := 0;
                    PSatz.PiInLabor.DatIn  := 0;
                    PSatz.PiInLabor.ZeitIn := 0;
                    PSatz.PiInLabor.WerAus := 0;
                    PSatz.PiInLabor.DatAus := 0;
                    PSatz.PiInLabor.ZeitAus := 0;
                    doSave := true;
                  end;
                1: begin
                    if PIAntStatus = 0 then
                    begin
                      PSatz.PiInLabor.WerIn  := Vali(pLbnt);
                      PSatz.PiInLabor.DatIn  := DatumVali(FormDatum(stDate));
                      PSatz.PiInLabor.ZeitIn := ZeitVali(FormDatum(tiTime));
                      PSatz.PiInLabor.WerAus := 0;
                      PSatz.PiInLabor.DatAus := 0;
                      PSatz.PiInLabor.ZeitAus := 0;
                      doSave := true;
                    end;
                  end;
                2: begin
                    if PIAntStatus = 1 then
                    begin
                      PSatz.PiInLabor.WerAus  := Vali(pLbnt);
                      PSatz.PiInLabor.DatAus  := DatumVali(FormDatum(stDate));
                      PSatz.PiInLabor.ZeitAus := ZeitVali(FormDatum(tiTime));
                      doSave := true;
                    end;
                  end;
              end;
            end; // { von if ((pIO='FRG') or (pIO='FRN')) then...}
            //
            if doSave then
            begin
              trace('SetProbBeglIOLabor- doSave = true');
              if ((pIO='FRG') or (pIO='FRN')) then // FRG=Freigegeben; FRN=Nicht Freigeg.
              begin
                PIAntStatus := PSatz.PBGenehmigung.Genehmigt;
              end
              else
              begin
                PIAntStatus := PSatz.PiInLabor.Status;
              end;
              fSeek(fPruef,sn);
              fWrite(fPruef,PSatz);
              NetUnLock(fPruef,sn,NetJobNr);
              //
              if (iZeileNum>0) and (iZeileNum<31) then
              begin
                if ((pIO='FRG') or (pIO='FRN')) then
                begin
                  Data.PruefAuftrag[iZeileNum].Genehmigt := PIAntStatus;
                end
                else
                begin
                  Data.PruefAuftrag[iZeileNum].StatusLabor := PIAntStatus;
                end;
                //
                SaveProbe(snProbe,Data);
                trace(Format('SetProbBeglIOLabor - Gespeichert --- Data.PruefAuftrag[iZeileNum].Genehmigt = %d',[Data.PruefAuftrag[iZeileNum].Genehmigt]));
                trace(Format('SetProbBeglIOLabor - Gespeichert --- Data.PruefAuftrag[iZeileNum].StatusLabor = %d',[Data.PruefAuftrag[iZeileNum].StatusLabor]));
                //
              end;
              //
            end
            else
            begin
              PIAntStatus := -1;
              NetUnLock(fPruef,sn,NetJobNr);  // fehlte hier, 09.01.2016 ES
              trace('SetProbBeglIOLabor - doSave = false');
            end;
            //
          end; { von if NetLock(fPruef, sn, NetJobNr) then...}
          //
        end { von if sn<>0 then...}
        else trace(Format('SetProbBeglIOLabor - PrüfKey "%s" nicht gefunden',[GetPruefKey(Data.PiDat,Data.PiLfd, iZeileNum)]));
        //
      end { von if snProbe>0 then}
      //
      else trace('SetProbBeglIOLabor - snProbe = 0');

      trace('SetProbBeglIOLabor - Leave' + #13#10);
    end; {SetProbBeglLabor}
    //
begin
  if (Zugriff.Nummer<>-1) and (Zugriff.Nummer<900) then begin
    ZurInfo(gx('845:Für diesen Programmteil haben Sie keine Berechtigung.'));
    exit;
  end;
  //if OpenPictureDialog1.Execute then
  //begin

  //Path:=ExtractFileDir(OpenPictureDialog1.FileName); //Get the path of the selected file
  Path := OrigDirVz + 'LAB-IMPORT\'; //Get the path of the selected file
  //
  //XF 17.12.2014 Beginn ---> Sicherheitsfrage, um falsche Auswahl zu vermeiden
  if (Zugriff.Nummer<>-1) then begin
    Path := InputBox('Pfad des Dateienordner (Leerpfad ==> EXIT)','Datei-Pfad LAB-IMPORT',Path);
    Path := Strip(Path);
    if Path='' then exit;
    ZurInfo('Ordner mit Dateien zu importieren: ' + Path);
  end;
  trace('PIInAusLabImport-Path ist '+Path);
  //XF 17.12.2014 Ende
  //XF 18.12.2014 Beginn
  if Zugriff.Nummer <> -1 then begin
    PathR := Path + 'AMPEL.ROT'; //Rot Datei
    if FindFirst(PathR, faArchive, SR) = 0 then begin
      WinClr('Upload ist jetzt nicht möglich weil...');
      WinSet('- Andere Probenbegleitschein sind gerade importiert');
      WinSet('- Reorganisierung läuft gerade');
      WinSet(' ');
      WinSet('Ampel-Datei ist ROT');
      WinSet('Bis GRUEN müssen wir warten');
      WinSet(' ');
      WinSet('Bitte, noch Mal versuchen');
      WinShowIcon(0,1,i);
      exit;  //Dürfen nichr reorganisieren
    end;
  end;
  //XF 18.12.2014 Ende



  DirList:=TStringList.Create;
  Stl:=TStringlist.Create;
  delFil := 0;
  try
    try
        if FindFirst(Path + 'LABPI*.TXT', faArchive, SR) = 0 then
        begin
          repeat
            DirList.Add(Path+SR.Name); //Fill the list
          until FindNext(SR) <> 0;
          FindClose(SR);
        end;
        //
        trace('PIInAusLabImport-Anzahl von Dateien ist: '+Stri(DirList.Count));
        //
      //do your stuff
        for i:= 0 to DirList.Count-1 do
        begin
          Stl.Clear;

          if FileExists(DirList[i])
          then Stl.LoadFromFile(DirList[i]);

          trace('PIInAusLabImport-Jetzt importieren: '+DirList[i]);
          try
            curLin := Stl[0];
          except
            on E : Exception do
            begin
              trace(DirList[i] + ' ist nicht ok!');
              continue;
            end;
          end;

          if (Pos('PI', curLin) <= 0)
          then begin
            trace('PIInAusLabImport - (Pos(''PI'', curLin) <= 0) : Zeichenfolge "PI" nicht gefunden!');
            continue;
          end;//if

          if not((Length(curLin)=33) or (Length(curLin)=37))
          then begin
            trace('PIInAusLabImport - not((Length(curLin)=33) or (Length(curLin)=37)) : Zeilenlänge ist ungültig!');
            continue;
          end;//if

          if (Pos('PI', curLin)>0) and ((Length(curLin)=33) or (Length(curLin)=37))
          then begin
            tmpPI  := Copy(curLin, 3, 10);
            tmpTst := Copy(curLin, 14, 2);
            tmpDat := Copy(curLin, 17, 8);
            tmpTim := Copy(curLin, 25, 4);
            tmpIO  := Copy(curLin, 30, 3);

            if Length(curLin)=37 then
              tmpLbnt := Copy(curLIn, 34, 4)
            else
              tmpLbnt := '0';
            //
            PIAntStatus := 0;
            SetProbBeglIOLabor(tmpPI, tmpTst, tmpDat, tmpTim, tmpIO, tmpLbnt); // PI aufrufen
          end;
          //
          trace(Format('PIInAusLabImport - PIAntStatus %d',[PIAntStatus]));
          if PIAntStatus > 0 then
            if DeleteFile(DirList[i])
            then begin
              delFil := delFil + 1;
              trace(Format('PIInAusLabImport - %s gelöscht',[DirList[i]]));
            end;
          trace(Format('PIInAusLabImport - Fertig %s' + #1#3#10,[DirList[i]]));
          //
          //
        end;
      except
        on E : Exception
        do begin
          trace('PIInAusLabImport --- '+ E.Message);
          raise;
        end;
      end;
    //
  finally
    Stl.Free;
    DirList.Free;
  end;
  //end;
  trace('PIInAusLabImport-Ende-Importiert count: '+stri(delFil));
  //
  if (Zugriff.Nummer<>-1) then begin
    ZurInfo('OK. Anzahl Dateien importiert: ' + Stri(delFil));
    exit;
  end;
end;
//XF 25.08.2014 Ende

//XF 25.11.2014 Beginn
procedure TMain.DeAktivierenKundenvonCSVDatei1Click(Sender:TObject);
var
  Path    : String;
  Stl     : TStringlist;
  nr      : Integer;
  strKNr  : string;
  strKAD  : string;
  KuSatz  : KundenType;
  KNr     : Integer;
  NetJobNr : Integer;
  i       : Integer;
  curLin  : string;
  AnzAkt  : Integer;
  AnzDea  : Integer;
  //
begin
  Path:=InputBox('Dateipfad','CSV Dateipfad (NULL=Abbrechen) ?','C:\Zips\LadisTemp\AD-Kunden.csv');
  if Length(Path)=0 then exit;
  NetJobNr:=99;  // muss definiert sein!
  Stl := TStringList.Create;
  if FileExists(Path) then
    Stl.LoadFromFile(Path);
  Try
    AnzAkt := 0;
    AnzDea := 0;
    for i:= 0 to Stl.Count-1 do begin
      curLin := Stl[i];
      strKNr := '';
      if length(curLin)=8 then begin
        strKNr := Copy(curLin, 0, 6);
        strKAD := Copy(curLin, 8, 1);
      end;
      if (Vali(strKNr)>0) and (Vali(strKAD)=0) or (Vali(strKAD)=1) then begin
        KNr := Vali(strKNr);
        nr := KundenNrVz.ReadInt(KNr);
        if NetLock(fKunden,nr,NetJobNr)
        then begin
          try
            GetKunde(KNr, KuSatz);
            KuSatz.Deaktiviert := Vali(strKAD);
            SaveKunde(nr,KuSatz);
          finally
            NetUnlock(fKunden, nr, NetJobNr);
          end;
          if Vali(strKAD)=0 then
            AnzAkt := AnzAkt + 1
          else
            AnzDea := AnzDea + 1;
        end;
      end;
    end;
  Finally
    Stl.Free;
  End;
  if (AnzAkt>0) or (AnzDea>0) then begin
    WinClr('Kunden aktivieren/deaktivieren - Zusammenfassung');
    WinSet('Aktive Kunden gelesen ....:' + stri(AnzAkt));
    WinSet('Deaktive Kunden gelesen ..:' + stri(AnzDea));
    WinShowIcon(0,1,i);
  end;
  //
end;
//XF 25.11.2014 Ende

procedure TMain.ProbeneingangClick(Sender: TObject);
var Prg : TProbeAuswahl;
begin
  if CheckZugriffT(60)=false then exit;
  Application.CreateForm(TProbeAuswahl,Prg);
  Prg.Run;

end;

procedure TMain.AllgemeineInfosmerken1Click(Sender: TObject);
var Prg : TInfoAuswahl;
begin
  if CheckZugriffT(200)=false then exit;
  Application.CreateForm(TInfoAuswahl,Prg);
  Prg.Run;
end;

procedure TMain.UpdateVorbereitenClick(Sender: TObject);
var nv,av,st : string;
    procedure DoCopy(fv,fn:shortstring);
    var os,ns : String;
        Attrs : integer;
    begin
      if FileExists(fn)
        then
          begin
            Attrs := FileGetAttr(fn);
            if Attrs and $07<>0
              then FileSetAttr(fn,Attrs and $fff8); // ohne read/hidden/system
            DeleteFile(fn);
          end;
      os:=fv;   // kopiere von... eingegebenes Verzeichnis
      ns:=fn;   // kopiere nach... aktuelles Programmverzeichnis
      if CopyFile(PChar(os),PChar(ns),true)
        then ZurInfo(gx('146:Das Update wurde gefunden und bereitgestellt.')); // ok
      SetStr(nv,WFix.LastUpdateVz,Sizeof(WFix.LastUpdateVz));
      SaveWFix;
      if FileExists(fn)
        then
          begin
            Attrs := FileGetAttr(fn);
            if Attrs and $07<>0
              then FileSetAttr(fn,Attrs and $fff8); // ohne read/hidden/system
          end;
    end;
begin
  //st:=ExtractFilePath(ParamStr(0));
  OpenDialog.Title:=gx('147:Update suchen und kopieren');
  OpenDialog.InitialDir:=Strip(WFix.LastUpdateVz);
  OpenDialog.DefaultExt:='';
  OpenDialog.Filter:='LaDIS-Update (cpr,upd,exe)|LADIS.CPR;LADIS.UPD;LADIS.EXE'; //##
  OpenDialog.FilterIndex:=1;

  if OpenDialog.Execute=false then exit;
  st:=OpenDialog.FileName;
  if FileExists(st)=false then exit;  // nur zur Sicherheit
  nv:=Ups(ExtractFilePath(ExpandFileName(st)));  // aktuelles Prg-Vz
  if (Rights(nv,1)<>'\') and (Rights(nv,1)<>':') then nv:=nv+'\';
  av:=Ups(ExtractFilePath(ExpandFileName(ParamStr(0))));  // aktuelles Prg-Vz
  if (nv=av) or (Length(nv)=0) then exit;

  try  {##}
    if FileExists(nv+'LADIS.CPR')    // als komprimierte .exe z.B. per Disk
      then DoCopy(nv+'LADIS.CPR',av+'LADIS.CPR')
      else
    if FileExists(nv+'LADIS.UPD')    // als exe, aber ohne Umfang
      then DoCopy(nv+'LADIS.UPD',av+'LADIS.UPD')
      else
    if FileExists(nv+'LADIS.EXE')    // als exe, aber umkopierbar als neue Version
      then DoCopy(nv+'LADIS.EXE',av+'LADIS.UPD')  {##}
      else ZurInfo(gx('148:An der angegebenen Position ist keine passende Datei zu finden.'));
  except
    ZurInfo(gx('149:Kein Zugriff auf ')+nv);
  end;
end;

procedure TMain.StatistikderProben1Click(Sender: TObject);
var Prg : TDruckFrage;
    SofortDruck, lTagesstatistik, lSummieren : boolean;                         //MD 12.07.2013
    NurKuNr, control, I: integer;                                               //MD 12.07.2013
    mj,VonMon,BisMon : TMonatJahr;
    d,VonPi,BisPi,VonPb,BisPb : TTag;
    mCmpSatzNr, sn,zb,zi,zm,z1,z2,z3,z0, PiSHeute, mAnalysenHeute,
    OffeneProben, OffeneAnalysen, PBsHeute : integer;
    zb_ITK,zi_ITK,zm_ITK,z1_ITK,z2_ITK,z3_ITK,z0_ITK: integer;                  //XF 16.06.2014
    found : boolean;
    st,sh : astring;
    Drucker : TDru;
    PiSatz : ProbenType;
    AnSatz : AnalyseType;
    KuSatz : KundenType;
    mProbeData: TProbeData;
    //PrSatz : Prueftype;                                                         //MD 12.07.2013
    procedure Einzelauswertung;
    var i,k,KuNr : integer;
    begin
      for k:=0 to 2 do
        begin
          KuNr:=PiSatz.KundenNummer0;
          if k=1 then KuNr:=PiSatz.KundenNummer1;
          if k=2 then KuNr:=PiSatz.KundenNummer2;
          if KuNr>0
           then
            if (NurKuNr=0) or (KuNr=NurKuNr)
            then
             with Drucker do
              begin
                if (PrintNr>68) or (PrintNr<=1)
                  then
                    begin
                      if PrintNr>1
                        then PrintNewpage;
                      StartPage(2,0,0);
                      PrintStand(gx('152:Statistik der Proben'));
                      RahmenXY(1,5,80,5,1,0,0);
                      PrintXY(1,5,gx('153:Proben-ID'));
                      PrintXY(14,5,gx('154:Kunde'));
                      PrintXY(41,5,gx('155:Prüfung'));
                      PrintXYR(80,5,gx('156:Status'));
                      PrintNr:=6;
                    end;
                PrintXY(1,-1,cxPI+GetPiKey(PiSatz.PiDat,PiSatz.PiLfd));
                GetKunde(KuNr,KuSatz);
                PrintXY(14,-1,Stri(KuSatz.Nummer)+' '+Strip(KuSatz.KKuerzel));
                //XF 16.06.2014 Beginn
                //zi:=zi+1;
                //if k>0 then zm:=zm+1;
                if KuNr > 10000
                  then begin
                    zi:=zi+1;
                    if k>0 then zm:=zm+1;
                  end
                  else begin
                    zi_ITK:=zi_ITK+1;
                    if k>0 then zm_ITK:=zm_ITK+1;
                  end;
                //XF 16.06.2014 Ende
                st:='';
                for i:=1 to MaxPruefAuftrag do
                  if (PiSatz.PruefAuftrag[i].Art>0) and (PiSatz.PruefAuftrag[i].FuerKunde=k)
                   then
                    if (PiSatz.PruefAuftrag[i].PBDat>=VonPb) and (PiSatz.PruefAuftrag[i].PBDat<=BisPb)
                     then
                      begin
                        GetAnalyseart(PiSatz.PruefAuftrag[i].Art,AnSatz);
                        st:=st+Strip(AnSatz.Kurztext)+' ';

                        //zb:=zb+1;                                             //XF 16.06.2014
                        if KuNr > 10000 then zb:=zb+1 else zb_ITK:=zb_ITK+1;    //XF 16.06.2014

                        if KuNr > 10000 then begin
                          case PiSatz.PruefAuftrag[i].PruefErgebnis of
                           0 : z0:=z0+1;
                           1 : z1:=z1+1;
                           2 : z2:=z2+1;
                           3 : z3:=z3+1;
                          end;
                        end
                        else begin
                          case PiSatz.PruefAuftrag[i].PruefErgebnis of
                           0 : z0_ITK:=z0_ITK+1;
                           1 : z1_ITK:=z1_ITK+1;
                           2 : z2_ITK:=z2_ITK+1;
                           3 : z3_ITK:=z3_ITK+1;
                          end;
                        end;
                      end;
                PrintXY(41,-1,st);
                case PiSatz.Gesamtergebnis of
                 1 : begin st:='ok';     end;
                 2 : begin st:='ok';     end;
                 3 : begin st:=gx('157:Fehler'); end;
                 else begin st:=gx('158:offen'); end;
                end;
                PrintXYR(80,PrintNr,st);
                PrintNewline;
              end;
        end;
    end;
begin

  // Unterscheidung: liste der wählbaren Analyse, PI-Datum von PI-Datum bis
  // PB-Datum von bis
  try
    if not fTagesstatistikInDB then
    begin
      if CheckZugriffT(126)=false
      then exit;
      Application.CreateForm(TDruckFrage,Prg);
      Prg.Init(3);
      if Prg.ShowModal<>mrOk
        then begin Prg.Free; exit; end;
      VonPi:=DatumVali(FormDatum(Prg.ZePiVonDat.Text));
      BisPi:=DatumVali(FormDatum(Prg.ZePiBisDat.Text));
      VonPb:=DatumVali(FormDatum(Prg.ZePbVonDat.Text));
      BisPb:=DatumVali(FormDatum(Prg.ZePbBisDat.Text));
      NurKuNr:=Vali(Prg.ZeKuNr.Text);
      SofortDruck:=Prg.CheckDrucker.Checked=false;
      lTagesstatistik:=Prg.cbTagesstatistik.Checked;
      Prg.Free;
    end
    else
      lTagesstatistik := true;

  //MD 12.07.2013 Beginn
    if lTagesstatistik
      then
        begin
          OffeneProben:= 0;
          OffeneAnalysen:= 0;
          PIsHeute:= 0;
          mAnalysenHeute := 0;
          PBsHeute:= 0;
          OpenArchiv(0);   // Archiv schließen
          //datum:='11.07.2013';                                                     //Zum Test
          ProbPiVz.FirstStr(sh,sn,found);
          mCmpSatzNr := 0;
          while found
          do begin
            if(mCmpSatzNr = sn)
            then exit;

            LoadProbe(sn,PiSatz);
            mCmpSatzNr := sn;
            if PISatz.Abgeschlossen = 0
            then begin
              lSummieren := false;
              if (PiSatz.KundenNummer0 > 10000)
              then lSummieren:= True;

              if (PiSatz.KundenNummer1 > 10000)
              then lSummieren:= True;

              if (PiSatz.KundenNummer2 > 10000)
              then lSummieren:= True;

              if lSummieren
              then begin
                OffeneProben := OffeneProben + 1;
                if PiSatz.PIDat = DatumVali(datum)
                then begin
                  PisHeute:= PisHeute + 1;
                  for I := 1 to MaxPruefauftrag
                  do begin
                    if PiSatz.PruefAuftrag[i].Art > 0
                    then begin
                      case Pisatz.PruefAuftrag[I].FuerKunde of
                        0: begin
                             if (PiSatz.KundenNummer0 > 10000) and (PiSatz.PruefAuftrag[I].Status < 2) then
                             begin
                                OffeneAnalysen := OffeneAnalysen + 1;
                                Inc(mAnalysenHeute);
                             end;
                           End;
                        1: begin
                             if (PiSatz.KundenNummer1 > 10000) and (PiSatz.PruefAuftrag[I].Status < 2) then
                             begin
                                OffeneAnalysen := OffeneAnalysen + 1;
                                Inc(mAnalysenHeute);
                             end;
                           End;
                        2: begin
                             if (PiSatz.KundenNummer2 > 10000) and (PiSatz.PruefAuftrag[I].Status < 2) then
                             begin
                                OffeneAnalysen := OffeneAnalysen + 1;
                                Inc(mAnalysenHeute);
                             end;
                           end;
                      end;//case
                    end;//if
                  end;//for
                end else
                begin
                  for I := 1 to MaxPruefauftrag
                  do begin
                    if PiSatz.PruefAuftrag[i].Art > 0
                    then begin
                          case Pisatz.PruefAuftrag[I].FuerKunde of
                            0: begin
                                 if (PiSatz.KundenNummer0 > 10000) and (PiSatz.PruefAuftrag[I].Status < 2)
                                 then OffeneAnalysen := OffeneAnalysen + 1;
                               End;
                            1: begin
                                 if (PiSatz.KundenNummer1 > 10000) and (PiSatz.PruefAuftrag[I].Status < 2)
                                 then OffeneAnalysen := OffeneAnalysen + 1;
                               End;
                            2: begin
                                 if (PiSatz.KundenNummer2 > 10000) and (PiSatz.PruefAuftrag[I].Status < 2)
                                 then OffeneAnalysen := OffeneAnalysen + 1;
                               End;
                          end;{case}
                        end;//if
                  end;//for
                end;//else
              end;//if
            end;//if

            for I := 1 to MaxPruefauftrag
            do begin
              if PiSatz.PruefAuftrag[i].Art > 0
              then begin
                //GetPruefung(PiSatz.PiDat,PiSatz.PiLfd,i,PrSatz);
                //if PrSatz.PbDat = DatumVali(datum)
                if PiSatz.Pruefauftrag[i].PBDat = DatumVali(datum)
                then Begin
                  case Pisatz.PruefAuftrag[I].FuerKunde of
                    0: begin
                         if (PiSatz.KundenNummer0 > 10000) and (PiSatz.PruefAuftrag[i].Status in [0,1,2])
                           then PBsHeute := PBsHeute + 1;
                        End;
                    1: begin
                         if (PiSatz.KundenNummer1 > 10000) and (PiSatz.PruefAuftrag[i].Status in [0,1,2])
                           then PBsHeute := PBsHeute + 1;
                       End;
                    2: begin
                         if (PiSatz.KundenNummer2 > 10000) and (PiSatz.PruefAuftrag[i].Status in [0,1,2])
                           then PBsHeute := PBsHeute + 1;
                       End;
                  end;//case
                end;//if
              end;//if
            end;//for
            ProbPiVz.NextStr(sh,sn,found);
          end;//while

          Bismon:=GetMjAusDat(Datumvali(datum));
  //          VonMon:=GetMjAusDat(Datumvali('01.05.2013'));
          VonMon:=BisMon - 2;     //Zwei Monate zurück
          for Mj := VonMon to BisMon
          do Begin
            if ArchivExists(mj)
            then begin
              OpenArchiv(mj);
              ArProbPiVz.FirstStr(sh,sn,found);
              while found
              do begin
                try
                  LoadArProbe(sn,PiSatz);
                  for I := 1 to MaxPruefauftrag
                  do begin
                    if PiSatz.Pruefauftrag[I].art > 0
                    then begin
                      //GetArPruefung(PiSatz.PiDat,PiSatz.PiLfd,i,PrSatz);
                      //if PrSatz.PbDat = datumvali(datum)
                      if PiSatz.Pruefauftrag[i].PBDat = datumvali(datum)
                      then begin
                        if (PiSatz.KundenNummer0 > 10000) and (Pisatz.PruefAuftrag[I].FuerKunde = 0) and (PiSatz.PruefAuftrag[i].Status in [0,1,2])
                        then PBsHeute := PBsHeute + 1;

                        if (PiSatz.KundenNummer1 > 10000) and (Pisatz.PruefAuftrag[I].FuerKunde = 1) and (PiSatz.PruefAuftrag[i].Status in [0,1,2])
                        then PBsHeute := PBsHeute + 1;

                        if (PiSatz.KundenNummer2 > 10000) and (Pisatz.PruefAuftrag[I].FuerKunde = 2) and (PiSatz.PruefAuftrag[i].Status in [0,1,2])
                        then PBsHeute := PBsHeute + 1;
                      end;//if
                    end;//if
                  end;//for
                finally
                  ArProbPiVz.NextStr(sh,sn,found);
                end;
              end;//while
            end;//if
            closeArchiv();
          end;//for

          if not fTagesstatistikInDB
          then begin
            WinClr(gx('5710:Probenstatistik'));
            WinSet(gx('5711:Offene Proben: ') + Stri(OffeneProben));
            WinSet(gx('5713:Offene Analysen: ') + Stri(OffeneAnalysen));
            WinSet(gx('5712:Proben heute: ') + Stri(PIsHeute));
            WinSet(gx('5714:Prüfberichte heute: ') + Stri(PBsHeute));
            WinShowIcon(0,1,control);
          end
          { TODO : TPerformanceInfoData.StaticSetBelegInfo }
          else begin
            mProbeData:= TProbeData.Create(nil);
            try
              //mProbeData.LadeTagesStatistik(now);
              TPerformanceInfoData.StaticSetBelegInfo(PIsHeute,
                                                      PBsHeute,
                                                      mAnalysenHeute,
                                                      DataDB.MainCon);
            finally
              mProbeData.Free;
            end;
          end;//if
        end
      else
        begin
  //MD 12.07.2013 Ende
          if BisPi<VonPi then exit;
          if BisPb<VonPb then exit;
          if BisPi=0 then BisPi:=DatumVali('31.12.2050');
          if VonPi=0 then VonPi:=DatumVali('01.01.1980');
          if BisPb=0 then BisPb:=DatumVali('31.12.2050');
          if VonPb=0 then VonPb:=0;  // Sonderfall: auch 0-Werte drucken können
          VonMon:=GetMjAusDat(VonPi);
          if VonPb=0 then VonMon:=GetMJ(1,2011);
          BisMon:=GetMjAusDat(BisPi);
          if BisPb>BisPi then BisMon:=GetMjAusDat(BisPb);

          zb:=0; zi:=0; zm:=0;
          z0:=0; z1:=0; z2:=0; z3:=0;

          zb_ITK:=0; zi_ITK:=0; zm_ITK:=0;
          z0_ITK:=0; z1_ITK:=0; z2_ITK:=0; z3_ITK:=0;
          Drucker:=TDru.Create();
          with Drucker do
            begin
              Drucker.Reset(0);
              Drucker.Titel:=gx('151:Statistik der Proben');
              for mj:=VonMon to BisMon do
                if ArchivExists(mj)
                  then
                    begin
                      OpenArchiv(mj);
                      ArProbPiVz.FirstStr(sh,sn,found);
                      while found do
                        begin
                          d:=DatumVali(sh[5]+sh[6]+'.'+sh[3]+sh[4]+'.'+sh[1]+sh[2]);
                          if (d>=VonPi) and (d<=BisPi)
                            then
                              begin
                                LoadArProbe(sn,PiSatz);
                                Einzelauswertung;
                              end;
                          ArProbPiVz.NextStr(sh,sn,found);
                        end;
                    end;
              OpenArchiv(0);   // Archiv schließen
              ProbPiVz.FirstStr(sh,sn,found);
              while found do
                begin
                  d:=DatumVali(sh[5]+sh[6]+'.'+sh[3]+sh[4]+'.'+sh[1]+sh[2]);
                  if (d>=VonPi) and (d<=BisPi)
                    then
                      begin
                        LoadProbe(sn,PiSatz);
                        Einzelauswertung;
                      end;
                  ProbPiVz.NextStr(sh,sn,found);
                end;

              if zi>0
                then
                  begin
  //XF 16.06.2014 Beginn
                    PrintLine(gx('5775:Kunden-Proben:'));
  //XF 16.06.2014 Ende
                    PrintLine(sx2(gx('159:%1 Proben und %2 Analysen'),Stri(zi),Stri(zb))+' ('+
                              sx3(gx('160:%1 ok, %2 Fehler, %3 offen'),Stri(z1+z2),Stri(z3),Stri(z0))+')');
                    if zm>0
                      then PrintLine(sx1(gx('161:%1 Zeilen sind wegen unterschiedlicher Kunden mehrfach aufgeführt.'),Stri(zm)));
                  end;

  //XF 16.06.2014 Beginn
              if zi_ITK>0
                then
                  begin
                    PrintLine(gx('5774:Interne Proben:'));
                    PrintLine(sx2(gx('159:%1 Proben und %2 Analysen'),Stri(zi_ITK),Stri(zb_ITK))+' ('+
                              sx3(gx('160:%1 ok, %2 Fehler, %3 offen'),Stri(z1_ITK+z2_ITK),Stri(z3_ITK),Stri(z0_ITK))+')');
                    if zm_ITK>0
                      then PrintLine(sx1(gx('161:%1 Zeilen sind wegen unterschiedlicher Kunden mehrfach aufgeführt.'),Stri(zm_ITK)));
                  end;
  //XF 16.06.2014 Ende
              if PrintNr>0 then PrintNewpage;
              if PrintPageNr>0
                then
                  if Sofortdruck
                    then Print
                    else Preview;
            end;
          Drucker.Free;
        end;
  except
  end;
end;

procedure TMain.DefErgebnistextClick(Sender: TObject);
var Prg : TDefErgebnisAuswahl;
begin
  if CheckZugriffT(36)=false then exit;
  Application.CreateForm(TDefErgebnisAuswahl,Prg);
  Prg.Run;
end;

procedure TMain.AuswAnalysenListeClick(Sender: TObject);
var Prg : TDruckFrage;
    i,AnArt,AnTeil,NurKuNr : integer;
    DruckArt : integer;
    SofortDruck : boolean;
    VonPi,BisPi : TTag;
    xfn,st,NurHerkunft : astring;
    mxc : integer;
    Grenzen : array [1..10] of real;
    fsExcel : TFileStream;
    Stl : TStringlist;
    HerkunftStl : TStringlist;
    Drucker : TDru;
    procedure Auswertung;
    var i,j,n,sn,z,ze,zz,KuNr,md : integer;
        mj,VonMon,BisMon : TMonatJahr;
        Anz : array [1..11] of integer;
        st : astring;
        von,bis : real;
        found : boolean;
        ProbenSatz : ProbenType;
        PrSatz : PruefType;
        KuSatz : KundenType;
        AnSatz : AnalyseType;
        Info : TInfoTextanzeige;
        procedure EineZeile(Wert:real);
        var //i : integer;
            st : astring;
        begin
          with Drucker do
            begin
              if (PrintNr<=1) or (PrintNr>70)
                then
                  begin
                    if PrintNr>1 then PrintNewpage;
                    StartPage(2,0,0);
                    PrintStand(gx('162:Auflistung der Werte'));
                    PrintXY(1,4,gx('163:Analyse ')+Stri(AnArt)+' '+Strip(AnSatz.Oberbegriff));
                    PrintXY(1,5,gx('164:Teilbereich ')+Stri(AnTeil)+' '+Strip(AnSatz.Teil[AnTeil].BezeichnungD));
                    PrintXY(1,6,gx('165:Zeitraum ')+DatumStri(VonPi)+' - '+DatumStri(BisPi));
                    if Length(NurHerkunft)>0 then Printword(gx('166:   Herkunftsland: ')+NurHerkunft);
                    SetSchrift(38,0,0,'');
                    PrintXY(1,8,gx('167:PI-Nummer'));
                    PrintXY(12,8,gx('168:Meßwert'));
                    PrintXY(22,8,gx('169:Herkunft'));
                    PrintXY(30,8,gx('170:Bezeichnung der Probe lt. Kunde'));
                    RahmenXY(1,8,80,8,1,0,0);
                    PrintNr:=10;
                  end;
              PrintXY( 1,-1,GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd));
              PrintXY(12,-1,Strr(Wert));
              st:=Strip(Probensatz.HerkunftslandKz);
              if (Length(st)=0) or (st = '_') then st:=Strip(KuSatz.LandKz);  //MD 28.07.2011

              {for i:=0 to HerkunftStl.Count-1 do
                begin
                  sh:=HerkunftStl[i];
                  i:=Pos('|',st);
                  if i>0 then if Strip(Copy(sh,j+1,5))=Strip(Probensatz.HerkunftslandKz)
                  j:=
                  if ValNr(HerkunftStl[i])=ProbenSatz.Herkunftsland
                  then begin st:=HerkunftStl[i]; break; end;
              i:=Pos('=',st); if i>0 then Delete(st,1,i);
              i:=Pos('|',st); if i>0 then Delete(st,i,255);}

              {for i:=0 to HerkunftStl.Count-1 do
                if ValNr(HerkunftStl[i])=ProbenSatz.Herkunftsland
                  then begin st:=HerkunftStl[i]; break; end;
              i:=Pos('=',st); if i>0 then Delete(st,1,i);
              i:=Pos('|',st); if i>0 then Delete(st,i,255);}
              PrintXY(22,-1,Copy(Strip(st),1,8));
              PrintXY(30,-1,Lefts(Strip(ProbenSatz.Charge1)+', '+Strip(ProbenSatz.Charge2),54));
              PrintNewline;
              z:=z+1;
            end;
        end;
        procedure EineExcelZeile(Wert:real);
        var i : integer;
            st,sh,hs : astring;
        begin
          {st:='';
          for i:=0 to HerkunftStl.Count-1 do
            if ValNr(HerkunftStl[i])=ProbenSatz.Herkunftsland
              then begin st:=HerkunftStl[i]; break; end;
          i:=Pos('=',st); if i>0 then Delete(st,1,i);
          i:=Pos('|',st); if i>0 then Delete(st,i,255);
          hs:=Strip(st);}
          hs:=Strip(Probensatz.HerkunftslandKz);
          if (Length(hs)=0) or (hs = '_') then hs:=Strip(KuSatz.LandKz);   //MD 28.07.2011
          st:=GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd)+';';
          sh:=DatumStri(ProbenSatz.PiDat);
          st:=st+Copy(sh,7,4)+';'+Copy(sh,4,2)+';'+Copy(sh,1,2)+';';
          sh:=Rdms(Wert);
          i:=Pos('.',sh); if i>0 then sh:=Copy(sh,1,i-1)+','+Copy(sh,i+1,255);
          st:=st+sh+';'+
              hs+';'+
              Strip(KuSatz.LandKz)+';'+
              Strip(KuSatz.KKuerzel)+';'+
              Strip(ProbenSatz.Charge1)+';'+
              Strip(ProbenSatz.Charge2)+
              #13#10;
          fsExcel.Write(st[1],Length(st));
          ze:=ze+1;
        end;
        procedure Einzelauswertung(aFlag:boolean);
        var i,l,kk : integer;
            sh : astring;
        begin
          if (ProbenSatz.PIDat>=VonPi) and (ProbenSatz.PiDat<=BisPi)
           then
            begin
             for kk:=0 to 2 do
             begin
             KuNr:=ProbenSatz.KundenNummer0;
             if kk=1 then KuNr:=ProbenSatz.KundenNummer1;
             if kk=2 then KuNr:=ProbenSatz.KundenNummer2;
             if KuNr>0
             then
             begin
              GetKunde(KuNr,KuSatz);
              sh:=Strip(ProbenSatz.HerkunftslandKz);
              if (Length(sh)=0) or (sh = '_') then sh:=Strip(KuSatz.LandKz); //MD 28.07.2011
              if (KuNr=NurKuNr) or (NurKuNr=0)
              then
              if (Length(NurHerkunft)=0) or (NurHerkunft=Ups(sh))
              then
               for i:=1 to MaxPruefAuftrag do
                if (ProbenSatz.PruefAuftrag[i].Art=AnArt) and
                   (ProbenSatz.PruefAuftrag[i].FuerKunde=kk)
                  then
                    begin
                      if aFlag
                        then GetArPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz)
                        else GetPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz);
                      j:=AnTeil;
                      if PrSatz.Status in [1,2]  // druckbar oder fertig gedruckt
                        then
                          if PrSatz.Messwert[j].Eingetragen>0
                            then
                              begin
                                n:=mxc+1;
                                for l:=mxc downto 1 do
                                  if Round(PrSatz.Messwert[j].Wert)<Grenzen[l]
                                    then n:=l;
                                if Round(PrSatz.Messwert[j].Wert)=0
                                  then n:=1;
                                if n>0
                                  then Anz[n]:=Anz[n]+1;

                               { if PrSatz.Messwert[j].Wert<=0
                                  then Anz[1]:=Anz[1]+1
                                  else
                                if PrSatz.Messwert[j].Wert<0.5
                                  then Anz[2]:=Anz[2]+1
                                  else
                                if PrSatz.Messwert[j].Wert<1
                                  then Anz[3]:=Anz[3]+1
                                  else Anz[4]:=Anz[4]+1;}

                                if kk>0 then md:=md+1;
                                if (DruckArt and 1)>0 then EineZeile(PrSatz.Messwert[AnTeil].Wert);
                                if (DruckArt and 2)>0 then EineExcelZeile(PrSatz.Messwert[AnTeil].Wert);
                              end;
                    end;
             end;
             end;
            end;
        end;
    begin
      Application.CreateForm(TInfoTextanzeige,Info);
      Info.SetMax(100,gx('171:Das Archiv wird durchsucht...'));
      VonMon:=GetMjAusDat(VonPi);
      BisMon:=GetMjAusDat(BisPi);
      if VonMon<GetMJ(1,2011) then VonMon:=GetMJ(1,2011);
      if BisMon>GetMJ(12,2050) then BisMon:=GetMJ(12,2050);

      i:=AnalyseVz.ReadInt(AnArt);
      LoadAnalyseart(i,AnSatz);
      z:=0; ze:=0;
      Clear(Anz,Sizeof(Anz));

      for mj:=VonMon to BisMon do
        if ArchivExists(mj)
          then
            begin
              zz:=0;
              OpenArchiv(mj);
              Info.SetMax(ArProbPiVz.Anzahl div 32,gx('606:Das Archiv ')+GiveMonatStr(mj)+gx('607: wird durchsucht'));
              ArProbPiVz.FirstStr(st,sn,found);
              while found do
                begin
                  zz:=zz+1;
                  if (zz and $1f)=$1f then Info.Up;
                  LoadArProbe(sn,ProbenSatz);
                  Einzelauswertung(true);
                  ArProbPiVz.NextStr(st,sn,found);
                end;
              Info.Up;
            end;
      OpenArchiv(0);


      Info.SetMax(ProbPiVz.Anzahl div 32,gx('173:Die Liste wird vorbereitet...'));
      zz:=0;
      ProbPiVz.FirstStr(st,sn,found);
      while found do
        begin
          zz:=zz+1;
          if (zz and $1f)=$1f then Info.Up;
          LoadProbe(sn,ProbenSatz);
          Einzelauswertung(false);
          ProbPiVz.NextStr(st,sn,found);
        end;
      Info.Free;
      if (DruckArt and 1)>0
        then
          with Drucker do
            begin
              if z>0
                then PrintLine(Stri(z)+gx('174: Pos.'));
              for i:=1 to mxc do
                begin
                  if i=1 then von:=0 else von:=Grenzen[i-1];
                  bis:=Grenzen[i]-0.01;
                  PrintXY(1,-1,gx('175:Anzahl Werte im Bereich ')+Rdms(von)+' - '+Rdms(bis));
                  PrintXY(42,-1,': '+Stri(Anz[i]));
                  PrintNewline;
                end;
              von:=Grenzen[mxc];
              PrintXY(1,-1,gx('176:Anzahl Werte im Bereich ')+Rdms(von)+gx('177: und höher'));
              PrintXY(42,-1,': '+Stri(Anz[mxc+1]));
              if PrintNr>1 then PrintNewpage;
            end
        else ZurInfo(sx2(gx('178:Es wurden %1 Einträge gefunden und in %2 geschrieben.'),Stri(ze),Ups(xfn)));
      WinClr(gx('179:Analyse der Proben '));
      WinSet(gx('180:Ergebnisse der Auswertungen im Zeitraum ')+DatumStri(VonPi)+' - '+DatumStri(BisPi));
      for i:=1 to mxc do
        begin
          if i=1 then von:=0 else von:=Grenzen[i-1];
          bis:=Grenzen[i]-0.01;
          st:=gx('181:Anzahl Werte im Bereich ')+Rdms(von)+' - '+Rdms(bis)+' : '+Stri(Anz[i]);
          WinSet(st);
        end;
      von:=Grenzen[mxc];
      st:=gx('182:Anzahl Werte im Bereich ')+Rdms(von)+gx('183: und höher : ')+Stri(Anz[mxc+1]);
      WinSet(st);
      j:=0;
      for i:=1 to mxc+1 do j:=j+Anz[i];
      WinSet(gx('184:Anzahl Proben insgesamt : ')+Stri(j));
      WinShowIcon(0,1,i);
    end;
begin
  if CheckZugriffT(118)=false then exit;
  //ZurInfo('Hier wird demnächst eine Auswertung abrufbar sein.');
  Application.CreateForm(TDruckFrage,Prg);
  Prg.Init(1);
  Prg.GrenzwertListe.Text:='5, 10, 20, 50';  // 0-4, 5-9, 10-19, 20-49, 50-
  if Prg.ShowModal<>mrOk
    then begin Prg.Free; exit; end;
  VonPi:=DatumVali(FormDatum(Prg.VonDat2.Text));
  BisPi:=DatumVali(FormDatum(Prg.BisDat2.Text));
  if BisPi=0 then BisPi:=DatumVali(Datum);
  SofortDruck:=Prg.CheckDrucker.Checked=false;
  AnArt:=ValNr(Prg.Analyseart2.Text);
  AnTeil:=ValNr(Prg.AnalyseTeil2.Text);
  xfn:=Strip(Prg.ExcelName2.Text);
  NurKuNr:=Vali(Prg.KuNr2.Text);
  st:=Strip(Prg.HerKunftsland2.Text);
  i:=Pos(' ',st);
  if i>0 then Delete(st,i,255);
  NurHerkunft:=Ups(st);
  DruckArt:=0;
  if Prg.DruckBox2.Checked then DruckArt:=DruckArt or 1;
  if Prg.ExcelBox2.Checked then DruckArt:=DruckArt or 2;
  Stl:=TStringlist.Create;
  st:=NoBlank(Prg.GrenzwertListe.Text);
  while Length(st)>0 do
    begin
      i:=Pos(',',st);
      if i=0 then i:=Length(st)+1;
      Stl.Add(Rdm(Valr(Copy(st,1,i-1))));
      Delete(st,1,i);
    end;
  Prg.Free;
  {winclr('stl');
  winset('stl.count='+stri(stl.count));
  for i:=0 to stl.count-1 do winset(stl[i]);
  winshowicon(0,1,i);}

  Stl.Sort;
  while (Stl.Count>0) and (Valr(Stl[0])=0) do Stl.Delete(0);
  mxc:=Stl.Count;
  if mxc>10 then mxc:=10;
  Clear(Grenzen,Sizeof(Grenzen));
  for i:=1 to mxc do Grenzen[i]:=Valr(Stl[i-1]);
  Stl.Free;

  if (AnTeil<1) or (AnTeil>MaxPruefItems) then exit;
  if AnArt=0 then exit;
  if BisPi<VonPi then exit;
  if mxc=0 then exit;
  if BisPi=0 then BisPi:=DatumVali('31.12.2050');
  if VonPi=0 then VonPi:=DatumVali('01.01.1980');

  HerkunftStl:=TStringlist.Create;
  GetZusatzStl(izuHerkunftsland,HerkunftStl, True);
  //HerkunftStl.LoadFromFile(NormDirvz+'HERKUNFT.TXT');  //##
  if (DruckArt and 1)>0
    then
      begin
        Drucker:=TDru.Create();
        Drucker.Reset(0);
        Drucker.Titel:=gx('186:Auswertung');
      end;
  if (DruckArt and 2)>0
    then
      begin
        if xfn='' then xfn:='AUSWERT.TXT';           //##
        fsExcel:=TFileStream.Create(xfn,fmOpenWrite or fmCreate or fmShareExclusive);
        fsExcel.Size:=0;
        st:=gx('187:PI-Nr;Jahr;Monat;Tag;Messwert;Herkunft;Land;Kunde;Probenbez1;Probenbez2')+#13#10;
        fsExcel.Write(st[1],Length(st));
      end;
  Auswertung;
  HerkunftStl.Free;
  if (DruckArt and 2)>0
    then fsExcel.Free;
  if (DruckArt and 1)>0
    then
      begin
        if Drucker.PrintPageNr>0
          then begin if SofortDruck then Drucker.Print else Drucker.Preview; end
          else Drucker.NoPrint;
        Drucker.Free;
      end;
end;

//MD 07.05.2013 Beginn
procedure TMain.Barcodesnachdrucken1Click(Sender: TObject);
var st:String;
    nr, lfd: Integer;
    Procedure Labeldrucken(ST:String);
    var i, sn: Integer;
        Data: Probentype;
        fRika : cardinal;
    begin {Labeldrucken}
      if Length(Strip(WFix.DruckerAnschluss[5]))=0 then exit;
      if Length(Strip(ST))=0 then exit;
      sn:=ProbPiVz.ReadStr(st);  // 10-stell. PI-Schlüssel
      if sn>0
        then
          begin
            LoadProbe(sn,Data);

            OpenComAnschluss(fRiKa);
            i:=1; WriteComEtikett(fRiKa, i, Data, 0);  // 0=PI
            CloseComAnschluss(fRiKa);
          end;
    end; {Labeldrucken}

begin {Barcodesnachdrucken1Click}
  if CheckZugriffT(61)=false then exit;
  repeat
    st:='';
    st:=Strip(InputBox(sx1(gx('2689:%1 per Scanner aufrufen'),cxPI),sx1(gx('2690:Bitte die %1-Nummer abscannen:'),cxPI),''));
    if Length(st)>0
     then
     begin
      if Length(st)=13
        then Delete(st,1,1);
      if Length(st)=11
        then st:=st+'0'; // manuelle Eingabe (11 Zeichen, ohne Prüfziffer)
      if Length(st)=12
       then
        begin
          if Lefts(st,1)='2'  // Kennzeichen für PB
            then
              begin
                st:=Copy(st,2,10);
//                StartPbeingabe(st);
                st:='';
              end
            else
          if Lefts(st,1)='1'  // Etikettendrucker gescannt
            then
              begin
                st:=Copy(st,2,10);
                Labeldrucken(st);  // PI aufrufen
              end
            else
          if Lefts(st,1)='3'  // PV-Etikettendrucker gescannt
            then
              begin
                st:=Copy(st,2,10);
//                StartPveingabe(st);  // PV aufrufen
                st:='';
              end
            else
          if (Lefts(st,1)='8') or // Probenbegleitschein gescannt
             (Lefts(st,1)='7')    //MD 28.09.2012 eingefügt wg. doppelter Barcode- Information
            then
              begin
                nr:=Vali(Copy(st,2,4));  // 1=Kennziffer, 2-5=ScanDat, 6-9=lfdnr 10-11=ulfd
                lfd:=Vali(Copy(st,6,4));
                st:=GetPiKey(ScanDatumtoDatum(nr),lfd);    // umsetzen auf normalen Suchstring
                if (nr>0) and (lfd>0)
                  then
                    begin
                      Labeldrucken(st); // PI aufrufen
                    end;
              end
            else ZurInfo(gx('2691:falsches Label gescannt !'));
        end
      else ZurInfo(gx('2692:falsches Label gescannt !'));
     end;
  until Length(st)=0;
end;{Barcodesnachdrucken1Click}
//MD 07.05.2013 Ende

//MD 21.10.2013 Beginn
procedure TMain.BelegeinsArchivdrucken1Click(Sender: TObject);
var prg:TBelegNachdruck;
begin
  Application.CreateForm(TBelegNachdruck,prg);
  Prg.Init;
end;


//MD 21.10.2013 Ende

procedure TMain.VerwLieferClick(Sender: TObject);
var Prg : TLieferAuswahl;
begin
  if CheckZugriffT(30)=false then exit;
  Application.CreateForm(TLieferAuswahl,Prg);
  Prg.Run;
end;

procedure TMain.VerwAdressenClick(Sender: TObject);
var Prg : TAdressAuswahl;
begin
  if CheckZugriffT(30)=false then exit;
  Application.CreateForm(TAdressAuswahl,Prg);
  Prg.Run;
end;

procedure TMain.UpdateInternetClick(Sender: TObject);
begin
  if CheckZugriffT(86)=false then exit;
  if FileExists('INTERUP.EXE')  //##
    then
      begin
        WinExec(PAnsiChar('INTERUP.EXE /U=LADISI'),SW_SHOWNORMAL); //##
        Sleep(1000);
      end
    else ZurInfo(gx('188:Die Datei INTERUP.EXE fehlt im Arbeitsverzeichnis.'));
end;

procedure TMain.DefinitionvonPollenarten1Click(Sender: TObject);
var Prg : TTextEingabe;
begin
  Application.CreateForm(TTextEingabe,Prg);
  Prg.Init(1);   // ermöglicht die Bearbeitung der Datei POLLEN.TXT
end;

procedure TMain.ListederaktivenPCs1Click(Sender: TObject);
var i,control : integer;
    Stl : TStringlist;
    min, max:integer;
begin
  Stl:=TStringlist.Create;
  try
    GetAktivePCliste(Stl);
    min:=0;
    max:=39;
    while (min<Stl.Count) do
    begin
      if max>=Stl.Count then max:=Stl.Count-1;
      WinClr(gx('214:Liste der aktiven PCs'));
      for i := min to max do WinSet(Stl[i]);
      WinShowIcon(0,1,control);
      if Stl.Count>max then
      begin
        min := max+1;
        max := min+40;
      end;
    end;
  finally
    Stl.Free;
  end;
  //WinClr(gx('214:Liste der aktiven PCs'));
  //for i:=0 to Stl.Count-1 do WinSet(Stl[i]);
  //WinShowIcon(0,1,control);
end;

procedure TMain.ListederINAktivenPCs1Click(Sender: TObject);
var i,control : integer;
    Stl : TStringlist;
    min, max:integer;
begin
  Stl:=TStringlist.Create;
  GetINAktivePCliste(Stl);
  min:=0;
  max:=39;
  while (min<Stl.Count) do
  begin
    if max>=Stl.Count then max:=Stl.Count-1;
    WinClr('Liste der IN-Aktiven PCs');
    for i := min to max do WinSet(Stl[i]);
    WinShowIcon(0,1,control);
    if Stl.Count>max then
    begin
      min := max+1;
      max := min+40;
    end;
  end;
  //WinClr(gx('214:Liste der INaktiven PCs'));
  //for i:=0 to Stl.Count-1 do WinSet(Stl[i]);
  //WinShowIcon(0,1,control);
end;

//XF 09.02.2015 Ende
procedure TMain.InhaltPCNetClick(Sender: TObject);
begin
  ListOutNetPcFile;
end;
//XF 09.02.2015 Ende

procedure TMain.Lsch1Click(Sender: TObject);
begin
  TKundeManager.StaticDeaktivere;
end;

procedure TMain.LscheneinesDatensatzesausderPrfdateiVorsicht1Click(
  Sender: TObject);
var snr  : integer;
    ArchivMJ : TMonatJahr;

begin
  ArchivMj:=GetMonatJahr(InputBox('Einzeldatensatz löschen','In welchem Archiv (0=lfd)?',''));
  if ArchivMj=0
    then
    else
      if ArchivExists(ArchivMj)=false
        then begin ZurInfo('Archiv '+GiveMonatStr(ArchivMj)+' ex. nicht.'); exit; end
        else OpenArchiv(ArchivMj);

  repeat
    snr:=Vali(InputBox('Einzeldatensatz löschen','Welche Prüf-Satznr löschen?',''));
    if snr>0
      then
        begin
          if ArchivMJ=0
            then
              begin
                if NetLock(fPruef,snr,0)=false then exit;
                try
                  Deletedatensatz(fPruef, snr);
                finally
                  NetUnlock(fPruef,snr,0)
                end;
              end
            else
              begin
                if NetLock(fArPruef,snr,0)=false then exit;
                try
                  Deletedatensatz(fArPruef, snr);
                finally
                  NetUnlock(fArPruef,snr,0)
                end;
              end;
        end;
  until snr=0;
end;

procedure TMain.LscheneinesDatensatzesausderPrfdateiVorsicht2Click(
  Sender: TObject);
var snr  : integer;
    ArchivMJ : TMonatJahr;

begin
  ArchivMj:=GetMonatJahr(InputBox('Einzeldatensatz aus der Probendatei löschen','In welchem Archiv (0=lfd)?',''));
  if ArchivMj=0
    then
    else
      if ArchivExists(ArchivMj)=false
        then begin ZurInfo('Archiv '+GiveMonatStr(ArchivMj)+' ex. nicht.'); exit; end
        else OpenArchiv(ArchivMj);

  repeat
    snr:=Vali(InputBox('Einzeldatensatz aus der Probendatei löschen','Welche Proben-Satznr löschen?',''));
    if snr>0
      then
        begin
          if ArchivMJ=0
            then
              begin
                if NetLock(fProben,snr,0)=false then exit;
                try
                  Deletedatensatz(fProben, snr);
                finally
                  NetUnlock(fProben,snr,0)
                end;
              end
            else
              begin
                if NetLock(fArProben,snr,0)=false then exit;
                try
                  Deletedatensatz(fArProben, snr);
                finally
                  NetUnlock(fArProben,snr,0)
                end;
              end;
        end;
  until snr=0;
end;


procedure TMain.Datensicherung1Click(Sender: TObject);
var control : integer;
    h : int64;
    r1,r2 : real;
    w1,w2,w3,w4 : cardinal;
    lw,st : astring;
    pc : pchar;
begin
  WinClr(gx('216:Datensicherung'));
  WinSet(gx('217:Mit dieser Funktion können Sie eine Datensicherung des gesamten LaDIS durchführen.'));
  //WinSet('Es werden alle Verzeichnisse gesichert, um eine komplette Sicherung zu erhalten.');
  WinSet(gx('218:Es werden nur die Daten-Dateien gesichert, nicht das Programm und Konstanten.'));
  WinSet(gx('219:Dazu benötigen Sie eine ZIP-Diskette, einen Netzwerkserver, einen Speicherstick oder'));
  WinSet(gx('220:ein anderes Speichermedium mit ausreichend Speicherkapazität.'));
  WinSet(gx('221:Nicht möglich sind Disketten, da diese einen viel zu kleinen Speicher darstellen und'));
  WinSet(gx('222:zudem sehr unsicher sind.'));
  WinSet(gx('223:Möchten Sie mit den zugehörigen Abfragen beginnen ?'));
  WinShowIcon(1,3,control);
  if control<>0 then exit;
  lw:=WFix.LastBackupLw;
  if (lw<'A') or (lw>'Z') then lw:='D';
  lw:=lw+':';
  lw:=Strip(InputBox(gx('224:Laufwerk eingeben'),gx('225:Laufwerksbuchstabe zur Speicherung eingeben:'),lw));
  if Length(lw)=0 then exit;
  lw:=Ups(Lefts(lw,1));
  if (lw<'A') or (lw>'Z') then exit;
  WFix.LastBackupLw:=lw[1];
  SaveWFix;
  lw:=lw+':';
  st:=lw+'\'+#0;
  pc:=addr(st[1]);
  GetDiskFreeSpace(pc,w1,w2,w3,w4);
  WinClr(gx('226:Speicherplatz prüfen'));
  r1:=1.0*w1*w2*w3/1024/1024;
  WinSet(gx('227:Auf dem Datenträger ')+lw+gx('228: sind noch ')+Rdms(r1)+gx('229: MB frei.'));
  h:=DirSize(OrigDirVz);
  r2:=h/1024/1024;
  WinSet(gx('230:Das Programm nimmt insgesamt ')+Rdms(r2)+gx('231: MB ein.'));
  WinSet(gx('232:Im gepackten Zustand wird die Größe auf weniger als die Hälfte schrumpfen.'));
  if r2/10>r1
    then
      begin
        WinSet(gx('233:Die Kapazität auf dem Datenträger reicht wahrscheinlich nicht aus.'));
        WinSet(gx('234:Erstellen Sie zunächst die Sicherungsdatei auf einer Festplatte und'));
        WinSet(gx('235:kopieren diese dann auf das Speichermedium.'));
        WinShowIcon(0,1,control);
        exit;
      end;
  if r2>r1
    then WinSet(gx('236:Der Speicherplatz kann sehr knapp werden, aber mit dem Packen könnte es klappen.'));
  WinSet(gx('237:Vor dem Einpacken wird das laufende Programm beendet.'));
  WinSet(gx('238:Möchten Sie mit der Datensicherung beginnen ?'));
  WinShowIcon(1,3,control);
  if control<>0 then exit;
  h:=DirSize(OrigDirVz+gx('239:Interup'));
  if (h>0) and (h<727000)
    then
      begin
        ZurInfo(gx('240:Die Datei INTERUP.exe ist zu alt. Die neue Version ist im Internet zu finden.'));
        exit;
      end;
  st:=OrigDirvz;
  if Pos(':',st)>0 then Delete(st,1,Pos(':',st));  // LW entfernen
  if Lefts(st,1)='\' then Delete(st,1,1);
  lw:=lw+st;
  if Rights(lw,1)='\' then Delete(lw,Length(lw),1);
  st:=OrigDirvz+'*.*';
  Close;
  Application.Terminate;
  //ZurInfo('InterUp.exe /SAVE /U='+lw+' '+st);
  WinExec(PAnsiChar('InterUp.exe /SAVE /U='+lw+' '+st),0);  //##
end;

procedure TMain.DBKundeninitialsieren1Click(Sender: TObject);
begin
//TParameterData.StaticInitFixPara;
 TKundeManager.StaticInitZahlziel;
//  TKundeManager.StaticInitXML(CurrentConString);
end;

procedure TMain.AnalysenauswertungbermehrereJahre2Click(Sender: TObject);
var Prg : TAuswertFrage;
begin
  if CheckZugriffT(122)=false then exit;
  Application.CreateForm(TAuswertFrage,Prg);
  Prg.Init(1);   // eigenständiges Modul
end;

//XF 07.12.2015 Beginn
procedure TMain.AnalysecodeausderPrfdateistimmen1Click(Sender: TObject);
var LfdNr,AnlyCode,snr, snrPruef  : integer;
    ArchivMJ : TMonatJahr;
    PINr: String;
    PrSatz : ProbenType;
    PfSatz : PruefType;
begin
  AnlyCode:=0;
  ArchivMj:=GetMonatJahr(InputBox('Analysecode aus der Prüfdatei stimmen','In welchem Archiv (0=lfd)?',''));
  if ArchivMj=0
    then
    else
      if ArchivExists(ArchivMj)=false
        then begin
          ZurInfo('Archiv '+GiveMonatStr(ArchivMj)+' ex. nicht.');
          exit;
        end
        else OpenArchiv(ArchivMj);

  repeat
    PINr:=InputBox('Analysecode aus der Prüfdatei stimmen','Welche PI-Nr (10stellig ohne "PI")?','');
    LfDNr:=vali(InputBox('Analysecode aus der Prüfdatei stimmen','Welche lfd. Nummer?',''));
    if (length(PINr)>0) and (LfdNr > 0)
      then
        begin
          if ArchivMJ=0 then
          begin
            snr:=ProbPiVz.ReadStr(PINr);
            LoadProbe(snr,PrSatz);
            snrPruef:= PruefVz.ReadStr(GetPruefKey(PrSatz.PIDat,PrSatz.PiLfd,LfdNr));
            GetPruefung(PrSatz.PIDat,PrSatz.PILfd,LfdNr,PfSatz);
          end
          else
          begin
            snr:=ArProbPiVz.ReadStr(PINr);
            LoadArProbe(snr,PrSatz);
            snrPruef:= ArPruefVz.ReadStr(GetPruefKey(PrSatz.PIDat,PrSatz.PiLfd,LfdNr));
            GetArPruefung(PrSatz.PIDat,PrSatz.PILfd,LfdNr,PfSatz);
          end;
          AnlyCode:=Vali(Inputbox('AnalyseNummer nachtragen','Welche Analysecode?',Stri(PrSatz.PruefAuftrag[LfDNr].Art)));
          if AnlyCode > 0 then
          begin
            Prsatz.PruefAuftrag[LfdNr].Art:= AnlyCode;
            Pfsatz.Analyseart:= AnlyCode;
            if ArchivMJ=0 then
            begin
              SaveProbe(snr,Prsatz);
              SavePruef(snrPruef,PfSatz);
            end
            else
            begin
                SaveArProbe(snr,Prsatz);
                SaveArPruef(snrPruef,PfSatz);
            end;
          end;
        end;
  until (length(PiNr)=0) or (LfdNr = 0) or (AnlyCode = 0);

  if ArchivMJ <> 0 then CloseArchiv;

end;
//XF 07.12.2015 Ende

//
//XF 20.04.2016 - Beginn
procedure TMain.FaktuDaten1Click(Sender: TObject);
begin
  TLafaktuManager.StaticDoFaktuSaetze;
end;

procedure TMain.FaktuDatenBerichtigenClick(Sender: TObject);
var paNr, KuNr : integer;
    st, paDatum : string;
    //
    r : real;
    Len, Nachkomma: integer;
    rst:string;
    //
begin
  { Versichedene Tests von andere Thema...
  r:=0.078;
  Len:=13;
  Nachkomma:=1;
  //str(r:Len:Nachkomma,rst);
  rst:=Rdmk(Len, Nachkomma, r);
  rst:=StringReplace(rst,' ','#',[rfReplaceAll]);
  ZurInfo('str(0.078:'+Stri(Len)+':'+Stri(Nachkomma)+',rst) = '+rst);
  }
  //
  st:=InputBox('FaktuVz-Datei berichtigen (Datum)','Möchten Sie das PA-Datum korrigieren?','nein');
  if (AnsiLowerCase(st)<>'ja')
    then exit;
  paNr:=ValNr(InputBox('FaktuVz-Datei berichtigen (Datum)','Tragen Sie die PA-Nr. ein (0=exit):','0'));
  if (paNr<=0)
    then exit;
  paDatum:=InputBox('FaktuVz-Datei berichtigen (Datum)','Tragen Sie das Datum ein (0=exit):','0');
  if (DatumTest(paDatum)=0) or (paDatum='0')
    then exit;
  KuNr:=ValNr(InputBox('FaktuVz-Datei berichtigen (Kunde-Nr)','Tragen Sie die Kunde-Nr. ein (0=exit):','0'));
  if (KuNr<=0)
    then exit;
  //
  st:=InputBox('* '+Stri(paNr)+' / '+paDatum,'Los?','nein');
  if (AnsiLowerCase(st)<>'ja')
    then exit;
  //
  PaNrFestEintragen(paNr, paDatum, KuNr);
  //
end;

procedure TMain.PaNrFestEintragen(pPANr:integer; pPADatum:string; pKuNr:integer);
var sn : integer;
    FaktuSatz : FaktuType;
    altDatum, altKuNr : string;
begin
  //sn:=FaktuVz.ReadInt(86206);
  sn:=FaktuVz.ReadInt(pPANr);
  if sn=0 then
  begin
    ZurInfo('PA-Nr. '+Stri(pPANr)+' nicht gefunden!');
    exit;
  end;
  fSeek(fFaktu,sn);
  fRead(fFaktu,FaktuSatz);
  altDatum := DatumStri(FaktuSatz.PiDat);
  altKuNr := Stri(FaktuSatz.KuNr);
  //FaktuSatz.PiDat:=DatumVali('27.07.2011');
  FaktuSatz.PiDat:=DatumVali(pPADatum);
  FaktuSatz.KuNr:=pKuNr;
  //
  fSeek(fFaktu,sn);
  fWrite(fFaktu,FaktuSatz);
  ZurInfo('Fertig. Altdatum:'+altDatum+' - Neudatum:'+pPADatum+
          '; Altkund:'+altKuNr+' - NeuKund:'+Stri(pKuNr));
end;
//XF 20.04.2016 - Ende
//


procedure TMain.AnalysenauswertungbermehrereJahre1Click(Sender: TObject);
var Prg : TDruckFrage;
    i,j,NurKuNrMx : integer;
    NurKuNr : array [1..20] of integer;
    DruckArt : integer;
    SofortDruck : boolean;
    xfn,st,NurHerkunft : astring;
    mxc : integer;
    Grenzen : array [1..10] of real;
    //Jahre : array [1..3] of integer;
    VonBis : array [1..3] of record von,bis : TTag; end;
    fsExcel : TFileStream;
    Stl : TStringlist;
    HerkunftStl : TStringlist;
    Analyseartenliste : TStringlist;
    Analyseartenteile : TStringlist;
    AnSatz : AnalyseType;
    Drucker : TDru;
    Kopf : record
               Jahr     : word;
               Sonstwas : word;
               Infos    : integer;
           end;

    procedure Auswertung;
    var i,j,k,l,n,sn,z,ze,zz,ArchivJahr,VonJahr,BisJahr,mk,kk,KuNr,md,ja : integer;
        MerkPos,MerkPos2 : int64;
        Anz : array [1..3,0..100,1..11] of integer;
        st,sh,fn : astring;
        von,bis : real;
        found,b,bk : boolean;
        fs : TFileStream;
        ProbenSatz : ProbenType;
        PrSatz : PruefType;
        KuSatz : KundenType;
        AnSatz,hAnSatz : AnalyseType;
        Info : TInfoTextanzeige;
        procedure EineZeile(Wert:real);
        var //i : integer;
            st : string;
        begin
          with Drucker do
            begin
              if (PrintNr<=1) or (PrintNr>70)
                then
                  begin
                    if PrintNr>1 then PrintNewpage;
                    StartPage(2,0,0);
                    PrintStand(gx('242:Auflistung der Werte'));
                    //PrintXY(1,4,'Analyse '+Stri(AnArt)+' '+Strip(AnSatz.Oberbegriff));
                    //PrintXY(1,5,'Teilbereich '+Stri(AnTeil)+' '+Strip(AnSatz.Teil[AnTeil].BezeichnungD));
                    //PrintXY(1,6,'Zeitraum '+DatumStri(VonPi)+' - '+DatumStri(BisPi));
                    if Length(NurHerkunft)>0 then Printword(gx('243:   Herkunftsland: ')+NurHerkunft);
                    SetSchrift(38,0,0,'');
                    PrintXY(1,8,gx('244:PI-Nummer'));
                    PrintXY(12,8,gx('245:Meßwert'));
                    PrintXY(22,8,gx('246:Herkunft'));
                    PrintXY(30,8,gx('247:Bezeichnung der Probe lt. Kunde'));
                    RahmenXY(1,8,80,8,1,0,0);
                    PrintNr:=10;
                  end;
              PrintXY( 1,-1,GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd));
              PrintXY(12,-1,Strr(Wert));
              st:=Strip(Probensatz.HerkunftslandKz);
              if (Length(st)=0) or (st = '_') then st:=Strip(KuSatz.LandKz);   //MD 28.07.2011

              {for i:=0 to HerkunftStl.Count-1 do
                begin
                  sh:=HerkunftStl[i];
                  i:=Pos('|',st);
                  if i>0 then if Strip(Copy(sh,j+1,5))=Strip(Probensatz.HerkunftslandKz)
                  j:=
                  if ValNr(HerkunftStl[i])=ProbenSatz.Herkunftsland
                  then begin st:=HerkunftStl[i]; break; end;
              i:=Pos('=',st); if i>0 then Delete(st,1,i);
              i:=Pos('|',st); if i>0 then Delete(st,i,255);}

              {for i:=0 to HerkunftStl.Count-1 do
                if ValNr(HerkunftStl[i])=ProbenSatz.Herkunftsland
                  then begin st:=HerkunftStl[i]; break; end;
              i:=Pos('=',st); if i>0 then Delete(st,1,i);
              i:=Pos('|',st); if i>0 then Delete(st,i,255);}
              PrintXY(22,-1,Copy(Strip(st),1,8));
              PrintXY(30,-1,Lefts(Strip(ProbenSatz.Charge1)+', '+Strip(ProbenSatz.Charge2),54));
              PrintNewline;
              z:=z+1;
            end;
        end;
        procedure EineExcelZeile(Wert:real);
        var i : integer;
            st,sh,hs : string;
        begin
          {st:='';
          for i:=0 to HerkunftStl.Count-1 do
            if ValNr(HerkunftStl[i])=ProbenSatz.Herkunftsland
              then begin st:=HerkunftStl[i]; break; end;
          i:=Pos('=',st); if i>0 then Delete(st,1,i);
          i:=Pos('|',st); if i>0 then Delete(st,i,255);
          hs:=Strip(st);}
          hs:=Strip(Probensatz.HerkunftslandKz);
          if (Length(hs)=0) or (hs = '_') then hs:=Strip(KuSatz.LandKz);   //MD 28.07.2011
          st:=GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd)+';';
          sh:=DatumStri(ProbenSatz.PiDat);
          st:=st+Copy(sh,7,4)+';'+Copy(sh,4,2)+';'+Copy(sh,1,2)+';';
          sh:=Rdms(Wert);
          i:=Pos('.',sh); if i>0 then sh:=Copy(sh,1,i-1)+','+Copy(sh,i+1,255);
          st:=st+sh+';'+
              hs+';'+
              Strip(KuSatz.LandKz)+';'+
              Strip(KuSatz.KKuerzel)+';'+
              Strip(ProbenSatz.Charge1)+';'+
              Strip(ProbenSatz.Charge2)+
              #13#10;
          fsExcel.Write(st[1],Length(st));
          ze:=ze+1;
        end;
    begin
      Application.CreateForm(TInfoTextanzeige,Info);
      Info.SetMax(100,gx('248:Das Archiv wird durchsucht...'));
      //VonJahr:=Vali(Copy(DatumStri(VonPi),7,4));
      //BisJahr:=Vali(Copy(DatumStri(BisPi),7,4));
      //VonJahr:=2003; BisJahr:=Vali(Rights(Datum,4));
      VonJahr:=Vali(Rights(Datum,4)); BisJahr:=VonJahr;
      for i:=1 to 3 do
        if (VonBis[i].von>0) and (Vali(Rights(DatumStri(VonBis[i].von),4))<VonJahr)
          then VonJahr:=Vali(Rights(DatumStri(VonBis[i].von),4));
      for i:=1 to 3 do
        if (VonBis[i].bis>0) and (Vali(Rights(DatumStri(VonBis[i].bis),4))<VonJahr)
          then VonJahr:=Vali(Rights(DatumStri(VonBis[i].bis),4));
      if VonJahr<2000 then VonJahr:=2000;
      if BisJahr>2050 then BisJahr:=2050;

      z:=0; ze:=0;
      Clear(Anz,Sizeof(Anz));
      Drucker.Reset(0);
      //Drucker.StartPage(2,0,0);
      Drucker.Titel:=gx('249:LaDIS-Auswertung');
     { with Drucker do
        begin
          PrintStand('Statistische Auswertung');
          if Length(NurHerkunft)>0 then PrintLine('Herkunftsland : '+NurHerkunft);
          PrintNr:=6;
          PrintXY(1,-1,'Analyten');
          PrintXY(30,-1,'Grenzwerte');
          PrintXYR(60,-1,'Jahr '+Stri(Jahre[1]));
          PrintXYR(70,-1,'Jahr '+Stri(Jahre[2]));
          PrintXYR(80,-1,'Jahr '+Stri(Jahre[3]));
          PrintNewline;
        end;}

      for ArchivJahr:=VonJahr to BisJahr do
        begin
          fn:=NormDirVz+'ARCHIV'+Rights(Stri(ArchivJahr),2)+'.DES';  //##
          fs:=nil;
          if FileExists(fn)
            then
              begin
                zz:=0;
                repeat
                  try
                    fs:=TFileStream.Create(fn,fmOpenRead or fmShareDenyNone);
                    zz:=-1;
                  except
                    zz:=zz+1;
                    if zz>50
                      then zz:=-2;  // fehlerhaft abbrechen
                    Sleep(100);
                  end;
                until zz<0;
                if zz=-1
                  then
                    begin
                      Info.SetMax(10,sx1(gx('250:Das Archiv %1 wird durchsucht'),Stri(ArchivJahr)));
                      MerkPos:=0;
                      fs.Position:=0;
                      fs.Read(Kopf,Sizeof(Kopf));
                      fs.Position:=Sizeof(Kopf);
                      if fs.Position<fs.Size-4
                        then                   // nur weitermachen, wenn Datei groß genug ist
                          repeat
                            mk:=fs.Position;
                            if mk>MerkPos
                              then
                                begin
                                  Info.Up;
                                  MerkPos:=MerkPos+fs.Size div 10;
                                end;
                            fs.Read(zz,4);  // Länge des Datenblocks
                            if zz=0
                              then break;
                            fs.Read(ProbenSatz,Sizeof(ProbenSatz));
                            MerkPos2:=fs.Position;
                            for kk:=0 to 2 do
                            begin
                            KuNr:=ProbenSatz.KundenNummer0;
                            if kk=1 then KuNr:=ProbenSatz.KundenNummer1;
                            if kk=2 then KuNr:=ProbenSatz.KundenNummer2;
                            if KuNr>0
                            then
                            begin
                            fs.Position:=MerkPos2;  // Pruefergebnisse+Analysen lesen
                            GetKunde(KuNr,KuSatz);
                            st:=Strip(ProbenSatz.HerkunftslandKz);
                            if (Length(st)=0) or (st = '_') then st:=Strip(KuSatz.LandKz);   //MD 28.07.2011
                            bk:=false;
                            if NurKuNrMx=0 then bk:=true;
                            for i:=1 to NurKuNrMx do
                              if KuNr=NurKuNr[i] then bk:=true;
                            if bk
                            then
                            if (Length(NurHerkunft)=0) or (NurHerkunft=Ups(st))
                            then
                             for i:=1 to MaxPruefAuftrag do
                              if (ProbenSatz.PruefAuftrag[i].Art>0)
                                then
                                  begin
                                    fs.Read(PrSatz,Sizeof(PrSatz));
                                    fs.Read(hAnSatz,Sizeof(hAnSatz));
                                    if (ProbenSatz.PruefAuftrag[i].FuerKunde=kk)
                                     then
                                        begin
                                          if PrSatz.Status in [1,2]  // druckbar oder fertig gedruckt
                                            then
                                              begin
                                                {ja:=0;
                                                if (ProbenSatz.PiDat>=DatumGeti(1,7,Jahre[1])) and
                                                   (ProbenSatz.PiDat<DatumGeti(1,7,Jahre[2]))
                                                  then ja:=1;
                                                if (ProbenSatz.PiDat>=DatumGeti(1,7,Jahre[2])) and
                                                   (ProbenSatz.PiDat<DatumGeti(1,7,Jahre[3]))
                                                  then ja:=2;}
                                                for ja:=1 to 3 do
                                                if VonBis[ja].bis>0
                                                then
                                                if (ProbenSatz.PiDat>=VonBis[ja].von) and (ProbenSatz.PiDat<=VonBis[ja].bis)
                                                then
                                                //j:=Vali(Rights(DatumStri(ProbenSatz.PiDat),4));
                                                //if j=Jahre[1] then ja:=1 else if j=Jahre[2] then ja:=2 else if j=Jahre[3] then ja:=3;
                                                for j:=1 to hAnsatz.AnzahlWerte do
                                                begin
                                                 k:=Analyseartenteile.IndexOf(Strip(hAnSatz.Teil[j].BezeichnungD))+1;
                                                 if (k>0) and (PrSatz.Messwert[j].Eingetragen>0)
                                                  then
                                                    begin
                                                      n:=mxc+1;
                                                      for l:=mxc downto 1 do
                                                        if Round(PrSatz.Messwert[j].Wert)<Grenzen[l]
                                                          then n:=l;
                                                      if Round(PrSatz.Messwert[j].Wert)=0
                                                        then n:=1;
                                                      if n>0
                                                        then Anz[ja,k,n]:=Anz[ja,k,n]+1;

                                                      //if (DruckArt and 1)>0 then EineZeile(PrSatz.Messwert[j].Wert);
                                                      //if (DruckArt and 2)>0 then EineExcelZeile(PrSatz.Messwert[j].Wert);
                                                    end;
                                                end;
                                              end;
                                        end;      {}
                                  end;
                            end;
                            end;
                            fs.Position:=Min(fs.Size,mk+zz);  // alte Pos + Länge
                          until fs.Position>=fs.Size-4;
                      Info.Up;
                    end;
                if fs<>nil
                  then fs.Free;
              end;
        end;

      Info.SetMax(ProbPiVz.Anzahl div 32,gx('251:Die Liste wird vorbereitet...'));
      zz:=0;
      ProbPiVz.FirstStr(st,sn,found);
      while found do
        begin
          zz:=zz+1;
          if (zz and $1f)=$1f then Info.Up;
          LoadProbe(sn,ProbenSatz);
          {ja:=0;
          if (ProbenSatz.PiDat>=DatumGeti(1,7,Jahre[1])) and
             (ProbenSatz.PiDat<DatumGeti(1,7,Jahre[2]))
            then ja:=1;
          if (ProbenSatz.PiDat>=DatumGeti(1,7,Jahre[2])) and
             (ProbenSatz.PiDat<DatumGeti(1,7,Jahre[3]))
            then ja:=2;}
          //j:=Vali(Rights(DatumStri(ProbenSatz.PiDat),4));
          //if j=Jahre[1] then ja:=1 else if j=Jahre[2] then ja:=2 else if j=Jahre[3] then ja:=3;
          for ja:=1 to 3 do
           if VonBis[ja].bis>0
           then
           if (ProbenSatz.PiDat>=VonBis[ja].von) and (ProbenSatz.PiDat<=VonBis[ja].bis)
           then
            begin
             b:=false;
             for kk:=0 to 2 do
               begin
                 KuNr:=ProbenSatz.KundenNummer0;
                 if kk=1 then KuNr:=ProbenSatz.KundenNummer1;
                 if kk=2 then KuNr:=ProbenSatz.KundenNummer2;
                 if KuNr>0
                   then
                     begin
                       GetKunde(KuNr,KuSatz);
                       sh:=Strip(ProbenSatz.HerkunftslandKz);
                       if (Length(sh)=0) or (sh = '_') then sh:=Strip(KuSatz.LandKz);   //MD 28.07.2011
                       bk:=false;
                       if NurKuNrMx=0 then bk:=true;
                       for i:=1 to NurKuNrMx do
                         if KuNr=NurKuNr[i] then bk:=true;
                       if bk
                         then
                           if (Length(NurHerkunft)=0) or (NurHerkunft=Ups(sh))
                             then
                               for i:=1 to MaxPruefAuftrag do
                                 if (ProbenSatz.PruefAuftrag[i].FuerKunde=kk)
                                   then
                                     if Analyseartenliste.IndexOf(Stri(ProbenSatz.PruefAuftrag[i].Art))>=0
                                       then
                                         begin
                                           GetPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz);
                                           if PrSatz.Status in [1,2]  // druckbar oder fertig gedruckt
                                             then b:=true;
                                         end;
                     end;
               end;
             if b
              then  // muss einmal gezählt werden
                for i:=1 to MaxPruefAuftrag do
                  if Analyseartenliste.IndexOf(Stri(ProbenSatz.PruefAuftrag[i].Art))>=0
                   then
                    begin
                      GetPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz);
                      GetAnalyseart(ProbenSatz.PruefAuftrag[i].Art,AnSatz);
                      if PrSatz.Status in [1,2]  // druckbar oder fertig gedruckt
                       then
                        for j:=1 to AnSatz.AnzahlWerte do
                          if PrSatz.Messwert[j].Eingetragen>0
                            then
                              begin
                                k:=Analyseartenteile.IndexOf(Strip(AnSatz.Teil[j].BezeichnungD))+1;
                                if k>0
                                  then
                                    begin
                                      n:=mxc+1;
                                      for l:=mxc downto 1 do
                                        if Round(PrSatz.Messwert[j].Wert)<Grenzen[l]
                                          then n:=l;
                                      if Round(PrSatz.Messwert[j].Wert)=0
                                        then n:=1;
                                      if n>0
                                        then Anz[ja,k,n]:=Anz[ja,k,n]+1;
                                    end;
                                //if kk>0 then md:=md+1;
                                //if (DruckArt and 1)>0 then EineZeile(PrSatz.Messwert[AnTeil].Wert);
                                //if (DruckArt and 2)>0 then EineExcelZeile(PrSatz.Messwert[AnTeil].Wert);
                              end;
                      z:=z+1;
                    end;
            end;
          ProbPiVz.NextStr(st,sn,found);
        end;
      Info.Free;
      if (DruckArt and 1)>0
        then
          with Drucker do
            begin
              for j:=1 to Analyseartenteile.Count do
              begin
                if (PrintNr>66) or (PrintNr=0)
                  then
                    begin
                      if PrintNr>0 then PrintNewpage;
                      Startpage(2,0,0);
                      PrintStand(gx('252:Statistische Auswertung'));
                      if Length(NurHerkunft)>0 then PrintLine(gx('253:Herkunftsland : ')+NurHerkunft);
                      PrintNr:=6;
                      PrintXY(1,-1,gx('254:Analyten'));
                      PrintXY(30,-1,gx('255:Grenzwerte'));
                     {PrintXYR(60,PrintNr-1,'7/'+Stri(Jahre[1]));
                      PrintXYR(60,-1,'-6/'+Stri(Jahre[2]));
                      PrintXYR(70,PrintNr-1,'7/'+Stri(Jahre[2]));
                      PrintXYR(70,-1,'-6/'+Stri(Jahre[3]));
                      PrintXYR(80,-1,'Summe');}
                      SetSchrift(30,0,0,'');
                      if VonBis[1].bis>0
                       then
                        begin
                          PrintXYR(60,PrintNr-1,DatumStri(VonBis[1].Von));
                          PrintXYR(60,-1,'-'+DatumStri(VonBis[1].Bis));
                        end;
                      if VonBis[2].bis>0
                       then
                        begin
                          PrintXYR(70,PrintNr-1,DatumStri(VonBis[2].Von));
                          PrintXYR(70,-1,'-'+DatumStri(VonBis[2].Bis));
                        end;
                      if VonBis[3].bis>0
                       then
                        begin
                          PrintXYR(80,PrintNr-1,DatumStri(VonBis[3].Von));
                          PrintXYR(80,-1,'-'+DatumStri(VonBis[3].Bis));
                        end;
                      SetSchrift(40,0,0,'');
                      PrintNewline;
                    end;
                RahmenXY(1,PrintNr,80,PrintNr-1,1,0,0);
                PrintXY(1,-1,Analyseartenteile[j-1]);
                for i:=1 to mxc do
                begin
                  if i=1 then von:=0 else von:=Grenzen[i-1];
                  bis:=Grenzen[i]-0.01;
                  PrintXY(30,-1,Rdms(von)+' - '+Rdms(bis));
                  {PrintXYR(60,-1,Stri(Anz[1,j,i]));
                  PrintXYR(70,-1,Stri(Anz[2,j,i]));
                  PrintXYR(80,-1,Stri(Anz[1,j,i]+Anz[2,j,i]));}
                  if VonBis[1].bis>0 then PrintXYR(60,-1,Stri(Anz[1,j,i]));
                  if VonBis[2].bis>0 then PrintXYR(70,-1,Stri(Anz[2,j,i]));
                  if VonBis[3].bis>0 then PrintXYR(80,-1,Stri(Anz[3,j,i]));
                  PrintNewline;
                end;
              von:=Grenzen[mxc];
              PrintXY(30,-1,Rdms(von)+gx('256: und höher'));
              i:=mxc+1;
              {PrintXYR(60,-1,Stri(Anz[1,j,i]));
              PrintXYR(70,-1,Stri(Anz[2,j,i]));
              PrintXYR(80,-1,Stri(Anz[1,j,i]+Anz[2,j,i]));}
              if VonBis[1].bis>0 then PrintXYR(60,-1,Stri(Anz[1,j,i]));
              if VonBis[2].bis>0 then PrintXYR(70,-1,Stri(Anz[2,j,i]));
              if VonBis[3].bis>0 then PrintXYR(80,-1,Stri(Anz[3,j,i]));
              PrintNewline;
              end;
              RahmenXY(1,PrintNr,80,PrintNr-1,1,0,0);
              //if z>0
              //  then PrintLine(Stri(z)+' Proben analysiert.');
              if PrintNr>1 then PrintNewpage;
            end
        else ZurInfo(sx2(gx('257:Es wurden %1 Einträge gefunden und in %2 geschrieben.'),Stri(ze),Ups(xfn)));
     { WinClr('Analyse der Proben ');
      WinSet('Ergebnisse der Auswertungen ');
      for i:=1 to mxc do
        begin
          if i=1 then von:=0 else von:=Grenzen[i-1];
          bis:=Grenzen[i]-0.01;
          st:='Anzahl Werte im Bereich '+Rdms(von)+' - '+Rdms(bis)+' : '+Stri(Anz[i]);
          WinSet(st);
        end;
      von:=Grenzen[mxc];
      st:='Anzahl Werte im Bereich '+Rdms(von)+' und höher : '+Stri(Anz[mxc+1]);
      WinSet(st);
      j:=0;
      for i:=1 to mxc+1 do j:=j+Anz[i];
      WinSet('Anzahl Proben insgesamt : '+Stri(j));
      WinShowIcon(0,1,i);}
    end;
begin
  if CheckZugriffT(122)=false then exit;
  //ZurInfo('Hier wird demnächst eine Auswertung abrufbar sein.');
  Application.CreateForm(TDruckFrage,Prg);
  Prg.Init(4);
  Prg.GrenzwertListe3.Text:='5, 10, 20, 50';  // 0-4, 5-9, 10-19, 20-49, 50-
 repeat
  if Prg.ShowModal<>mrOk
    then begin Prg.Free; exit; end;
  {Jahre[1]:=ValNr(Prg.Jahr33.Text)-2;
  Jahre[2]:=ValNr(Prg.Jahr33.Text)-1;
  Jahre[3]:=ValNr(Prg.Jahr33.Text);}
  Clear(VonBis,Sizeof(VonBis));
  VonBis[1].von:=DatumVali(FormDatum(Prg.Von331.Text));
  VonBis[1].bis:=DatumVali(FormDatum(Prg.Bis331.Text));
  VonBis[2].von:=DatumVali(FormDatum(Prg.Von332.Text));
  VonBis[2].bis:=DatumVali(FormDatum(Prg.Bis332.Text));
  VonBis[3].von:=DatumVali(FormDatum(Prg.Von333.Text));
  VonBis[3].bis:=DatumVali(FormDatum(Prg.Bis333.Text));

  SofortDruck:=Prg.CheckDrucker.Checked=false;
  xfn:=Strip(Prg.ExcelName2.Text);

  NurKuNrMx:=0;
  for i:=0 to Prg.KuNr3.Lines.Count-1 do
    begin
      j:=ValNr(Prg.KuNr3.Lines[i]);
      if j>0 then begin NurKuNrMx:=NurKuNrMx+1; NurKuNr[NurKuNrMx]:=j; end;
    end;
  st:=Strip(Prg.HerKunftsland3.Text);
  i:=Pos(' ',st);
  if i>0 then Delete(st,i,255);
  NurHerkunft:=Ups(st);
  DruckArt:=0;
  if Prg.DruckBox2.Checked then DruckArt:=DruckArt or 1;
  if Prg.ExcelBox2.Checked then DruckArt:=DruckArt or 2;
  Analyseartenliste:=TStringlist.Create;
  Analyseartenteile:=TStringlist.Create;
  for i:=0 to Prg.Analysearten3.Lines.Count-1 do
    begin
      j:=ValNr(Prg.Analysearten3.Lines[i]);
      GetAnalyseart(j,AnSatz);
      if AnSatz.Nummer>0 then Analyseartenliste.Add(Stri(AnSatz.Nummer));
      for j:=1 to AnSatz.AnzahlWerte do
        begin
          st:=Strip(AnSatz.Teil[j].BezeichnungD);
          if Analyseartenteile.IndexOf(st)<0
            then Analyseartenteile.Add(st);
        end;

    end;
  Stl:=TStringlist.Create;
  st:=NoBlank(Prg.GrenzwertListe3.Text);
  while Length(st)>0 do
    begin
      i:=Pos(',',st);
      if i=0 then i:=Length(st)+1;
      Stl.Add(Rdm(Valr(Copy(st,1,i-1))));
      Delete(st,1,i);
    end;

  // Prg.Free; nicht freigeben wegen endlos
  {winclr('stl');
  winset('stl.count='+stri(stl.count));
  for i:=0 to stl.count-1 do winset(stl[i]);
  winshowicon(0,1,i);}

  Stl.Sort;
  while (Stl.Count>0) and (Valr(Stl[0])=0) do Stl.Delete(0);
  mxc:=Stl.Count;
  if mxc>10 then mxc:=10;
  Clear(Grenzen,Sizeof(Grenzen));
  for i:=1 to mxc do Grenzen[i]:=Valr(Stl[i-1]);
  Stl.Free;

  if mxc>0
    then
      begin
        HerkunftStl:=TStringlist.Create;
        HerkunftStl.LoadFromFile(NormDirvz+'HERKUNFT.TXT');  //##
        if (DruckArt and 1)>0
          then
            begin
              Drucker:=TDru.Create();
              Drucker.Reset(0);
              Drucker.Titel:=gx('259:Auswertung');
            end;
        if (DruckArt and 2)>0
          then
            begin
              if xfn='' then xfn:='AUSWERT.TXT';             //##
              fsExcel:=TFileStream.Create(xfn,fmOpenWrite or fmCreate or fmShareExclusive);
              fsExcel.Size:=0;
              st:=gx('260:PI-Nr;Jahr;Monat;Tag;Messwert;Herkunft;Land;Kunde;Probenbez1;Probenbez2')+#13#10;
              fsExcel.Write(st[1],Length(st));
            end;
        Auswertung;
        HerkunftStl.Free;
        if (DruckArt and 2)>0
          then fsExcel.Free;
        if (DruckArt and 1)>0
          then
            begin
              if Drucker.PrintPageNr>0
                then begin if SofortDruck then Drucker.Print else Drucker.Preview; end
                else begin Drucker.NoPrint; ZurInfo(gx('261:Keine Meßwerte gefunden.')); end;
              Drucker.Free;
            end;
      end;
 until SofortDruck=false;  // endlose Schleife bei direktem Drucken
 Prg.Free;
end;

procedure TMain.DefinitionLagerraum1Click(Sender: TObject);
var Prg : TTextEingabe;
begin
  Application.CreateForm(TTextEingabe,Prg);
  Prg.Init(16);   // ermöglicht die Bearbeitung der Datei LABOR.TXT
end;

procedure TMain.AnzahlPBsundPAsermitteln1Click(Sender: TObject);
var control,i,j,sn,mx,zz{,mk,VonJahr,BisJahr,ArchivJahr,MerkPos} : integer;
    VonDat,BisDat : TTag;
    mj,VonMon,BisMon : TMonatJahr;
    found : boolean;
    sh{,fn} : astring;
    //fs : TFilestream;
    ProbenSatz : ProbenType;
    PrSatz : PruefType;
    //hAnSatz : AnalyseType;
    MitSatz : ZugriffType;
    {Kopf : record
               Jahr     : word;
               Sonstwas : word;
               Infos    : integer;
           end;}
    Info : TInfoTextanzeige;
    PbStl,PiStl,PuStl : TStringlist;
    PiArr,PbArr,PuArr : array [0..500] of integer;
    Drucker : TDru;
    procedure PiZaehlen(nr:integer);
    var i : integer;
        st : string;
    begin
      st:=Stri(nr);
      i:=PiStl.IndexOf(st);
      if i<0
        then begin PiStl.Add(st); i:=PiStl.IndexOf(st); end;
      if (i>=0) and (i<100)
        then PiArr[i]:=PiArr[i]+1;
    end;
    procedure PbZaehlen(nr:integer);
    var i : integer;
        st : string;
    begin
      st:=Stri(nr);
      i:=PbStl.IndexOf(st);
      if i<0
        then begin PbStl.Add(st); i:=PbStl.IndexOf(st); end;
      if (i>=0) and (i<100)
        then PbArr[i]:=PbArr[i]+1;
    end;
    procedure PuZaehlen(nr:integer);
    var i : integer;
        st : string;
    begin
      st:=Stri(nr);
      i:=PuStl.IndexOf(st);
      if i<0
        then begin PuStl.Add(st); i:=PuStl.IndexOf(st); end;
      if (i>=0) and (i<100)
        then PuArr[i]:=PuArr[i]+1;
    end;
begin
  if CheckZugriffT(124)=false then exit;
  WinClr(gx('262:Anzahl PBs und PIs ermitteln'));
  WinSet(gx('263:Diese Funktion sucht in einem zu bestimmenden Zeitraum die Anzahl der PBs und PIs'));
  WinSet(gx('264:heraus und zeigt diese sortiert nach Eingabekürzeln an.'));
  WinSet(gx('265:Der Vorgang kann einige Zeit dauern, da auch die Archive durchsucht werden.'));
  WinShowIcon(2,1,control);
  if control<>0 then exit;
  VonDat:=DatumVali(FormDatum(InputBox(gx('266:Anzahl PBs und PIs ermitteln'),gx('267:Von Datum:'),'01.01.'+Copy(Datum,7,4))));
  if VonDat=0 then exit;
  BisDat:=DatumVali(FormDatum(InputBox(gx('268:Anzahl PBs und PIs ermitteln'),gx('269:Bis Datum:'),Datum)));
  if BisDat=0 then exit;
  if BisDat<VonDat then exit;
  PbStl:=TStringlist.Create;
  PiStl:=TStringlist.Create;
  PuStl:=TStringlist.Create;
  Clear(PiArr,Sizeof(PiArr));
  Clear(PbArr,Sizeof(PbArr));
  Clear(PuArr,Sizeof(PuArr));

  VonMon:=GetMjAusDat(VonDat);
  BisMon:=GetMjAusDat(BisDat);
  if VonMon<GetMJ(1,2011) then VonMon:=GetMJ(1,2011);
  if BisMon>GetMJ(12,2050) then BisMon:=GetMJ(12,2050);

  Application.CreateForm(TInfoTextanzeige,Info);
  for mj:=VonMon to BisMon do
    if ArchivExists(mj)
      then
        begin
          OpenArchiv(mj);
          Info.SetMax(ArProbPiVz.Anzahl div 32,gx('270:Das Archiv wird durchsucht...')+GiveMonatStr(mj));
          zz:=0;
          ArProbPiVz.FirstStr(sh,sn,found);
          while found do
            begin
              zz:=zz+1;
              if (zz and $1f)=$1f then Info.Up;
              LoadArProbe(sn,ProbenSatz);
              if (ProbenSatz.PIDat>=VonDat) and (ProbenSatz.PIDat<=BisDat)
                then PiZaehlen(ProbenSatz.ErfassKz);
              for j:=1 to MaxPruefAuftrag do
               if ProbenSatz.PruefAuftrag[j].Art>0
                then
                 if ProbenSatz.PruefAuftrag[j].Status in [0,1,2]  // druckbar oder fertig gedruckt
                  then
                   if (ProbenSatz.PruefAuftrag[j].PBDat>=VonDat) and (ProbenSatz.PruefAuftrag[j].PbDat<=BisDat)
                   then
                    begin
                      GetArPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,j,PrSatz);
                      if PrSatz.Status in [0,1,2]  // druckbar oder fertig gedruckt
                        then
                          if (PrSatz.PbDat>=VonDat) and (PrSatz.PbDat<=BisDat)
                            then
                              begin
                                PbZaehlen(PrSatz.ErfassKz);
                                PuZaehlen(PrSatz.UnterschriftNr);
                              end;
                    end;
              ArProbPiVz.NextStr(sh,sn,found);
            end;
          Info.Up;
        end;
  OpenArchiv(0);  // schließt das Archiv

  Info.SetMax(ProbPiVz.Anzahl div 32,gx('272:Die aktuellen Proben werden durchsucht...'));
  zz:=0;
  ProbPiVz.FirstStr(sh,sn,found);
  while found do
    begin
      zz:=zz+1;
      if (zz and $1f)=$1f then Info.Up;
      LoadProbe(sn,ProbenSatz);
      if (ProbenSatz.PIDat>=VonDat) and (ProbenSatz.PIDat<=BisDat)
        then PiZaehlen(ProbenSatz.ErfassKz);
      for j:=1 to MaxPruefAuftrag do
       if ProbenSatz.PruefAuftrag[j].Art>0
        then
         if ProbenSatz.PruefAuftrag[j].Status in [0,1,2]  // druckbar oder fertig gedruckt
          then
          if (ProbenSatz.PruefAuftrag[j].PBDat>=VonDat) and (ProbenSatz.PruefAuftrag[j].PbDat<=BisDat)
           then
            begin
              GetPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,j,PrSatz);
              if PrSatz.Status in [0,1,2]  // druckbar oder fertig gedruckt
                then
                  if (PrSatz.PbDat>=VonDat) and (PrSatz.PbDat<=BisDat)
                    then
                      begin
                        PbZaehlen(PrSatz.ErfassKz);
                        PuZaehlen(PrSatz.UnterschriftNr);
                      end;
            end;
      ProbPiVz.NextStr(sh,sn,found);
    end;
  Info.Up;

  Drucker:=TDru.Create();
  Drucker.Reset(0);
  Drucker.Titel:=gx('273:Auswertung');
  with Drucker do
    begin
      mx:=Max(PbStl.Count,PiStl.Count);
      mx:=Max(mx,PuStl.Count);
      for i:=0 to mx-1 do
        begin
          if (PrintNr=0) or (PrintNr>68)
            then
              begin
                if PrintNr>0 then PrintNewpage;
                StartPage(2,0,0);
                PrintStand(gx('274:Auswertung PIs und PBs'));
                PrintLine(gx('275:im Zeitraum ')+DatumStri(VonDat)+' - '+DatumStri(BisDat));
                PrintNewline;
                SetSchrift(32,0,0,'');
                PrintXYR(10,-1,gx('276:Anzahl PIs'));
                PrintXY (12,-1,gx('277:Erfassungskürzel'));
                PrintXYR(35,-1,gx('278:Anzahl PBs'));
                PrintXY (37,-1,gx('279:Erfassungskürzel'));
                PrintXY (56,-1,gx('280:Anzahl Unterschriften'));
                SetSchrift(36,0,0,'');
                RahmenXY(1,PrintNr,80,PrintNr,1,0,0);
                PrintNewline;
              end;
          if i<PiStl.Count
            then
              begin
                PrintXYR(10,-1,Stri(PiArr[i]));
                GetZugriff(Vali(PiStl[i]),MitSatz);
                PrintXY(12,-1,PiStl[i]+' '+Strip(MitSatz.Kuerzel));
              end;
          if i<PbStl.Count
            then
              begin
                PrintXYR(35,-1,Stri(PbArr[i]));
                GetZugriff(Vali(PbStl[i]),MitSatz);
                PrintXY(37,-1,PbStl[i]+' '+Strip(MitSatz.Kuerzel));
              end;
          if i<PuStl.Count
            then
              begin
                PrintXYR(60,-1,Stri(PuArr[i]));
                GetZugriff(Vali(PuStl[i]),MitSatz);
                PrintXY(62,-1,PuStl[i]+' '+Strip(MitSatz.Kuerzel));
              end;
          PrintNewline;
        end;
      if PrintNr>0
        then
          begin
            PrintNewline;
            zz:=0;
            for i:=0 to PiStl.Count-1 do zz:=zz+PiArr[i];
            PrintXYR(10,-1,Stri(zz));
            PrintXY(12,-1,gx('281:Summe'));
            zz:=0;
            for i:=0 to PbStl.Count-1 do zz:=zz+PbArr[i];
            PrintXYR(35,-1,Stri(zz));
            PrintXY(37,-1,gx('282:Summe'));
            zz:=0;
            for i:=0 to PuStl.Count-1 do zz:=zz+PuArr[i];
            PrintXYR(60,-1,Stri(zz));
            PrintXY(62,-1,gx('283:Summe'));
            PrintNewpage;
          end;
    end;
  PiStl.Free;
  PbStl.Free;
  PuStl.Free;
  Info.Free;
  Drucker.Preview;
  Drucker.Free;
end;

procedure TMain.APIProbenohneAuftragerfassen1Click(Sender: TObject);
var Prg : TAvProbeAuswahl;
begin
  if CheckZugriffT(60)=false then exit;
  Application.CreateForm(TAvProbeAuswahl,Prg);
  Prg.Run;
end;

//MD 24.07.2013 Beginn
procedure TMain.Arbeitsstationstoppen1Click(Sender: TObject);
var prg:TWrkStnStop;
begin
  Application.CreateForm(TWrkStnStop,prg);
  Prg.Init;
  { Prg.AlleStoppen; }
end;
//MD 24.07.2013 Ende

procedure TMain.DefinitionvonSchwermetallen1Click(Sender: TObject);
var Prg : TTextEingabe;
begin
  Application.CreateForm(TTextEingabe,Prg);
  Prg.Init(17);   // ermöglicht die Bearbeitung der Datei METALLE.TXT
end;

procedure TMain.WelcherKundehateineAnalysegehabt1Click(Sender: TObject);
var Prg : TDruckFrage;
    VonJahr,BisJahr,DruckArt : integer;
    SofortDruck : boolean;
    VonPi,BisPi : TTag;
    xfn,st,AnArt,Keyst : astring;
    fsExcel : TFileStream;
    Drucker : TDru;
//    AnzArr : array [0..3000] of word;
//    PanrArr : array [0..3000] of integer;
    mSortListe : TStringlist;
    mSammelListe : TStringlist;
    mAuswertung : TStringlist;
    I, j: Integer;

    procedure Auswertung;
    var j,sn,kn,z,ze,zz,KuNr : integer;
        mj,VonMon,BisMon : TMonatJahr;
        sh : astring;
        found : boolean;
        ProbenSatz : ProbenType;
        PrSatz : PruefType;
        KuSatz : KundenType;
        Info : TInfoTextanzeige;
        procedure EineZeile(sn:integer; aAuswertung : TStringlist);
        begin
          //if sn>3000 then exit;
          with Drucker do
            begin
              if (PrintNr<=1) or (PrintNr>70)
                then
                  begin
                    if PrintNr>1 then PrintNewpage;
                    StartPage(2,0,0);
                    PrintStand(gx('284:Bestellung von Analysen'));
                    PrintXY(1,4,gx('285:Analyse ')+AnArt);
                    PrintXY(1,6,gx('286:Zeitraum ')+DatumStri(VonPi)+' - '+DatumStri(BisPi));
                    SetSchrift(38,0,0,'');
                    PrintXY(1,8,gx('287:Ku-Nr'));
                    PrintXY(9,8,gx('288:Kunde'));
                    PrintXY(55,8,gx('289:Land'));
                    PrintXYR(68,8,gx('290:Anzahl'));
                    PrintXYR(80,8,gx('291:letzte PaNr'));
                    RahmenXY(1,8,80,8,1,0,0);
                    PrintNr:=10;
                  end;
              PrintXY( 1,-1,Stri(KuNr));
              PrintXY(9,-1,Copy(Strip(KuSatz.Firma)+' '+Strip(KuSatz.Zusatz1),1,45));
              PrintXY(55,-1,Copy(Strip(KuSatz.LandKz),1,8));
              PrintXYR(68,-1,aAuswertung.Values['Anzahl']);
              PrintXYR(80,-1,aAuswertung.Values['PaNr']);
//              PrintXYR(68,-1,Stri(AnzArr[sn]));
//              PrintXYR(80,-1,Stri(PaNrArr[sn]));
              PrintNewline;
              z:=z+1;
            end;
        end;
        procedure EineExcelZeile(sn:integer; aAuswert : TStringlist);
        var st : astring;
        begin
      //    if sn>3000 then exit;
//          st:=Stri(KuNr)+';'+Strip(KuSatz.Firma)+' '+Strip(KuSatz.Zusatz1)+';'+
//              Strip(KuSatz.LandKz)+';'+
//              Stri(AnzArr[sn])+';'+
//              Stri(PaNrArr[sn])+
//              #13#10;
          st:=Stri(KuSatz.Nummer)+';'+Strip(KuSatz.Firma)+' '+Strip(KuSatz.Zusatz1)+';'+
              Strip(KuSatz.LandKz)+';'+
              aAuswert.Values['Anzahl'] +';'+
              aAuswert.Values['PaNr']+
              #13#10;
          fsExcel.Write(st[1],Length(st));
          ze:=ze+1;
        end;
        procedure Einzelauswertung(aFlag:boolean);
        var i,k,kk,sn, mIndex, mAnz : integer;
            st : astring;
        begin
          for kk:=0 to 2 do
           begin
             KuNr:=ProbenSatz.KundenNummer0;
             if kk=1 then KuNr:=ProbenSatz.KundenNummer1;
             if kk=2 then KuNr:=ProbenSatz.KundenNummer2;
             if KuNr>0
             then
             begin
              sn:=KundenNrVz.ReadInt(KuNr);
//              if sn>3000 then sn:=3000; // max. array beachten
              for i:=1 to MaxPruefAuftrag do
                if (ProbenSatz.PruefAuftrag[i].FuerKunde=kk) and
                   (ProbenSatz.PruefAuftrag[i].Art>0)
                  then
                    begin
                      if aFlag
                        then GetArPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz)
                        else GetPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz);
                      if PrSatz.Status in [1,2]  // druckbar oder fertig gedruckt
                        then
                          begin
                            st:=Stri(ProbenSatz.PruefAuftrag[i].Art);
                            Delete(st,Length(st),1);   // Format 2+6+1 umsetzen
                          //trace(Stri(KuNr)+' a='+st+'  '+datumstri(PrSatz.PiDat)+'-'+Stri(PrSatz.PiLfd));
                            st:=Rights('000000'+st,6); // Applica-Format: 6 relevante Stellen
                            j:=0;
                            for k:=1 to Length(AnArt) do
                              if (AnArt[k]<>'?') and (st[k]<>AnArt[k]) then j:=1;
                            if j=0 then
                            begin
                              mIndex := mSammelListe.IndexOf(IntTostr(sn));
                              if mIndex < 0 then
                              begin
                                mAuswertung := TStringlist.Create;
                                mAuswertung.Values['Anzahl'] := '1';
                                mSammelListe.AddObject(IntTostr(sn),mAuswertung);
                              end
                              else
                              begin
                                mAuswertung := TStringlist(mSammelListe.Objects[mIndex]);
                                mAnz := StrToInt(mAuswertung.Values['Anzahl']) + 1;
                                mAuswertung.Values['Anzahl'] := IntToStr(mAnz);
                              end;
                              mAuswertung.Values['PaNr'] := IntTostr(PrSatz.PaNr);
                        //      AnzArr[sn]:=AnzArr[sn]+1;
                        //      PaNrArr[sn]:=PrSatz.PaNr;
                            end;
                          end;
                      //else trace(Stri(KuNr)+' a='+Stri(ProbenSatz.PruefAuftrag[i].Art)+'  '+
                      //     datumstri(PrSatz.PiDat)+'-'+Stri(PrSatz.PiLfd)+' stat='+Stri(PrSatz.Status));
                    end;
             end;
           end;
        end;
    begin
      VonJahr:=Vali(Copy(DatumStri(VonPi),7,4));
      BisJahr:=Vali(Copy(DatumStri(BisPi),7,4));
      if VonJahr<2000 then VonJahr:=2000;
      if BisJahr>2050 then BisJahr:=2050;
      z:=0; ze:=0;
//      Clear(AnzArr,Sizeof(AnzArr));

      VonMon:=GetMjAusDat(VonPi);
      BisMon:=GetMjAusDat(BisPi);
      if VonMon<GetMJ(1,2011) then VonMon:=GetMJ(1,2011);
      if BisMon>GetMJ(12,2050) then BisMon:=GetMJ(12,2050);

      Application.CreateForm(TInfoTextanzeige,Info);
      for mj:=VonMon to BisMon do
       if ArchivExists(mj)
       then
        begin
          OpenArchiv(mj);
          Info.SetMax(ArProbPiVz.Anzahl div 32,gx('292:Das Archiv wird durchsucht...')+GiveMonatStr(mj));
          zz:=0;
          ArProbPiVz.FirstStr(keyst,kn,found);
          while found do
            begin
              zz:=zz+1;
              if (zz and $1f)=$1f then Info.Up;
              LoadArProbe(kn,ProbenSatz);
              if (ProbenSatz.PIDat>=VonPi) and (ProbenSatz.PiDat<=BisPi)
                then Einzelauswertung(true);
              ArProbPiVz.NextStr(Keyst,kn,found);
            end;
          Info.Up;
        end;

      Info.SetMax(ProbPiVz.Anzahl div 32,gx('294:Die Liste wird vorbereitet...'));
      zz:=0;
      ProbPiVz.FirstStr(keyst,kn,found);
      while found do
        begin
          zz:=zz+1;
          if (zz and $1f)=$1f then Info.Up;
          LoadProbe(kn,ProbenSatz);
          if (ProbenSatz.PIDat>=VonPi) and (ProbenSatz.PiDat<=BisPi)
            then Einzelauswertung(false);
          ProbPiVz.NextStr(Keyst,kn,found);
        end;
      Info.Up;
      if (DruckArt and 2)>0
        then
          begin
            for j := 0 to mSammelListe.Count-1 do
            begin
              sn := StrToInt(mSammelListe[j]);
              LoadKunde(sn,KuSatz);
              mAuswertung := TStringlist(mSammelListe.Objects[j]);
              mAuswertung.Values['SatzNr'] := mSammelListe[j];
              mSortListe.AddObject(Strip(KuSatz.Firma), mAuswertung);
            end;
            mSortListe.Sort;
            for j := 0 to mSortListe.Count-1 do
            begin
              //KundenNrVz.FirstInt(KuNr,sn,found);
            //  while found do
                begin
                //  if sn<=3000
                  // then
                //    if AnzArr[sn]>0
                  //   then
                       begin
                         mAuswertung := TStringlist(mSortListe.Objects[j]);
                         sn := StrToInt(mAuswertung.Values['SatzNr']);
                         LoadKunde(sn,KuSatz);
                         EineExcelZeile(sn,mAuswertung);
                       end;
            //      KundenNrVz.NextInt(KuNr,sn,found);
                end;
            end;
          end;
      Info.Free;
      if (DruckArt and 1)>0
        then
            begin
              for j := 0 to mSortListe.Count-1 do
//              KundenSuVz.FirstStr(sh,sn,found);
//              while found do
              begin
               // if sn<=3000
               //  then
               //   if AnzArr[sn]>0
               //    then
                    begin
                      mAuswertung := TStringlist(mSortListe.Objects[j]);
                      sn := StrToInt(mAuswertung.Values['SatzNr']);
                      LoadKunde(sn,KuSatz);
                      KuNr:=KuSatz.Nummer;
                      EineZeile(sn,mAuswertung);
                    end;
                KundenSuVz.NextStr(sh,sn,found);
              end;
          if Drucker.PrintNr>0 then Drucker.PrintNewpage;
            end
        else ZurInfo(sx2(gx('295:Es wurden %1 Einträge gefunden und in %2 geschrieben.'),Stri(ze),Ups(xfn)));
    end;
begin
  if CheckZugriffT(123)=false then exit;

  mSammelListe := TStringlist.Create;
  mSortListe := TStringlist.Create;
  try
    Application.CreateForm(TDruckFrage,Prg);
    Prg.Init(5);
    if Prg.ShowModal<>mrOk
      then begin Prg.Free; exit; end;
    VonPi:=DatumVali(FormDatum(Prg.VonDat1.Text));
    BisPi:=DatumVali(FormDatum(Prg.BisDat1.Text));
    if BisPi=0 then BisPi:=DatumVali(Datum);
    SofortDruck:=Prg.CheckDrucker.Checked=false;
    AnArt:=NoBlank(Prg.KuNr1.Text);
    xfn:=Strip(Prg.ExcelName1.Text);
    fsExcel:=nil;
    DruckArt:=0;
    if Prg.DruckBox2.Checked then DruckArt:=DruckArt or 1;
    if Prg.ExcelBox2.Checked then DruckArt:=DruckArt or 2;
    Prg.Free;
    if Length(AnArt)=0 then exit;
    if BisPi<VonPi then exit;
    if BisPi=0 then BisPi:=DatumVali('31.12.2050');
    if VonPi=0 then VonPi:=DatumVali('01.01.1980');
//    Clear(AnzArr,Sizeof(AnzArr));


    if (DruckArt and 1)>0
      then
        begin
          Drucker:=TDru.Create();
          Drucker.Reset(0);
          Drucker.Titel:=gx('297:Auswertung');
        end;
    if (DruckArt and 2)>0
      then
        begin
          if xfn='' then xfn:='AUSWERT.TXT';  //##
          fsExcel:=TFileStream.Create(xfn,fmOpenWrite or fmCreate or fmShareExclusive);
          fsExcel.Size:=0;
          st:=gx('298:KuNr;Kunde;Land;Anzahl;PaNr;')+#13#10;
          fsExcel.Write(st[1],Length(st));
        end;
    Auswertung;
    if (DruckArt and 2)>0
      then fsExcel.Free;
    if (DruckArt and 1)>0
      then
        begin
          if Drucker.PrintPageNr>0
            then begin if SofortDruck then Drucker.Print else Drucker.Preview; end
            else Drucker.NoPrint;
          Drucker.Free;
        end;
  finally
    for I := 0 to mSammelListe.Count-1 do
    begin
      if Assigned(mSammelListe.Objects[i]) then
        mSammelListe.Objects[i].Free;
    end;
    mSammelListe.Free;
    mSortListe.Free;
  end;
end;

procedure TMain.WIP2Click(Sender: TObject);
begin
  TWIP_CSVgegenDB_Form.Create(Application).Show;
end;

procedure TMain.Wirtschaftsprfer1Click(Sender: TObject);
begin
  if not CheckZugriff(279)
  then begin
    LadisMessage(cKeineBerechtigung + ' (279)!');
    exit;
  end;

  TLafaktuManager.StaticAuswertWirtschaftsprueferDB(false, // Kein AUTO-RUN
                                                    IncludeTrailingPathDelimiter(NormDirVz)+'Reporting\FiBu Übergabe\2015\');
end;

procedure TMain.WirtschaftsprferCSVListe1Click(Sender: TObject);
begin
  if not CheckZugriff(279)
  then begin
    LadisMessage(cKeineBerechtigung + ' (279)!');
    exit;
  end;

  TLafaktuManager.StaticAuswertWirtschaftsprueferCSV(false, // Kein AUTO-RUN
                                                     IncludeTrailingPathDelimiter(NormDirVz)+'Reporting\FiBu Übergabe\2015\');
end;

procedure TMain.DoppeltePBNummernsuchen1Click(Sender: TObject);
var j,k,sn,kn,hn,z,control : integer;
    Dat : TTag;
    ds,sh : astring;
    found : boolean;
    buf : array [1..999] of integer;
    ProbenSatz : ProbenType;
    PSatz : PruefType;
begin
  Dat:=DatumVali(FormDatum(InputBox(gx('316:Doppelte PB-Nr suchen'),gx('317:PB-Nummern mit Datum prüfen:'),Datum)));
  ds:=DatumStri(Dat);
  ds:=Copy(ds,9,2)+Copy(ds,4,2)+Copy(ds,1,2);
  z:=0;
  Clear(buf,Sizeof(buf));
  ProbPbVz.SetQuickFlag(true);
  ProbPbVz.FirstStr(sh,sn,found);
  while found do
    begin
      if Copy(sh,1,6)=ds
        then
          begin
            j:=Vali(Copy(sh,7,3));
            if (j>0) and (j<=999)
              then
                begin
                  if buf[j]>0
                    then
                      begin
                        hn:=0;
                        fSeek(fProben,sn);
                        fRead(fProben,ProbenSatz);
                        WinClr(gx('318:PB-Doppel gefunden (a)'));
                        WinSet(cxPB+sh+gx('319: für KuNr.')+Stri(ProbenSatz.KundenNummer0)+
                                gx('320: ist doppelt vorhanden.'));
                        WinSet(gx('321:Soll die PB-Nummer gelöscht (freigegeben) werden ?'));
                        WinShowIcon(3,3,control);
                        if control=0
                         then hn:=sn
                         else
                           begin
                             fSeek(fProben,buf[j]);
                             fRead(fProben,ProbenSatz);
                             WinClr(gx('322:PB-Doppel gefunden (b)'));
                             WinSet(cxPB+sh+gx('323: für KuNr.')+Stri(ProbenSatz.KundenNummer0)+
                                    gx('324: ist doppelt vorhanden.'));
                             WinSet(gx('325:Soll die PB-Nummer gelöscht (freigegeben) werden ?'));
                             WinShowIcon(3,3,control);
                             if control=0
                               then hn:=buf[j];
                           end;
                        if hn>0
                         then
                         begin
                          fSeek(fProben,hn);
                          fRead(fProben,ProbenSatz);
                          for k:=1 to MaxPruefItems do
                          if (ProbenSatz.PruefAuftrag[k].PBDat=Dat) and
                             (ProbenSatz.PruefAuftrag[k].PBLfd=j)
                            then
                              begin
                                kn:=PruefVz.ReadStr(GetPruefKey(ProbenSatz.PiDat,ProbenSatz.PiLfd,k));
                                if kn>0
                                  then
                                    begin
                                      fSeek(fPruef,kn);
                                      fRead(fPruef,PSatz);
                                      PSatz.PbDat:=0;
                                      PSatz.PbLfd:=0;
                                      fSeek(fPruef,kn);
                                      fWrite(fPruef,PSatz);
                                    end;
                                ProbenSatz.PruefAuftrag[k].PBDat:=0;
                                ProbenSatz.PruefAuftrag[k].PBLfd:=0;
                                fSeek(fProben,hn);
                                fWrite(fProben,ProbenSatz);
                                z:=z+1;
                                break;
                              end;
                         end;
                      end
                    else buf[j]:=sn;
                end;
          end;
      ProbPbVz.NextStr(sh,sn,found);
    end;
  ProbPbVz.SetQuickFlag(false);
  ZurInfo(Stri(z)+gx('326: PBs waren am ')+DatumStri(Dat)+gx('327: doppelt vorhanden.'));
end;

procedure TMain.DoppelteProbenstzesuchen1Click(Sender: TObject);
begin
  if CheckZugriffT(84)=false
  then exit;

  TDoppelteForm.StaticShowDoppelte;
end;

procedure TMain.ExcelAusgabevonWerteneinerAnalyse1Click(Sender: TObject);
var Prg : TAuswertFrage;
begin
  if CheckZugriffT(117)=false then exit;
  Application.CreateForm(TAuswertFrage,Prg);
  Prg.Init(3);   // eigenständiges Modul
end;

procedure TMain.AllePrfberichteeinesKunden1Click(Sender: TObject);
var Prg : TAuswertFrage;
begin
  if CheckZugriffT(119)=false then exit;
  Application.CreateForm(TAuswertFrage,Prg);
  Prg.Init(4);   // eigenständiges Modul
end;

procedure TMain.AllePrfberichteeinesKundendetailliert1Click(Sender: TObject);
var Prg : TAuswertFrage;
begin
  if CheckZugriffT(119)=false then exit;
  Application.CreateForm(TAuswertFrage,Prg);
  Prg.Init(13);   // eigenständiges Modul
end;

procedure TMain.AllePIseinerAnalysemitrotgelbgrn1Click(Sender: TObject);
var Prg : TDruckFrage;
    i,VonJahr,BisJahr,DruckArt,mxKu : integer;
    SofortDruck : boolean;
    VonPi,BisPi : TTag;
    xfn,st,AnArt,Keyst : astring;
    KuArr : array [0..10] of integer;
    fsExcel : TFileStream;
    Drucker : TDru;
    procedure Auswertung;
    var i,sn,kn,z,ze,zz : integer;
        mj,VonMon,BisMon : TMonatJahr;
        found : boolean;
        ProbenSatz : ProbenType;
        PrSatz : PruefType;
        KuSatz : KundenType;
        Info : TInfoTextanzeige;
        MerkSatz : record PiDat:TTag; PiLfd:word; KuNr:integer; Land:char3; Erg:byte; end;
        ms: TMemorystream;
        AnzArr : array [1..3] of integer;
        procedure EineDruckZeile;
        var i : integer;
            st : string;
        begin
          with Drucker do
            begin
              if (PrintNr<=1) or (PrintNr>70)
                then
                  begin
                    if PrintNr>1 then PrintNewpage;
                    StartPage(2,0,0);
                    PrintStand(gx('330:Statistik von Analysen'));
                    PrintXY(1,4,gx('331:Analyse ')+AnArt);
                    if mxKu>0
                      then
                        begin
                          st:=gx('332:nur Kunde: ');
                          for i:=1 to mxKu do
                            begin
                              st:=st+Stri(KuArr[i]);
                              if i<mxKu then st:=st+', ';
                            end;
                          PrintXY(1,5,st);
                        end;
                    PrintXY(1,6,gx('333:Zeitraum ')+DatumStri(VonPi)+' - '+DatumStri(BisPi));
                    SetSchrift(36,0,0,'');
                    PrintXY(1,8,gx('334:PI-Nr'));
                    PrintXYR(17,8,gx('335:Ku-Nr'));
                    PrintXY(19,8,gx('336:Kunde'));
                    PrintXY(63,8,gx('337:Land'));
                    PrintXY(68,8,gx('338:rot'));
                    PrintXY(72,8,gx('339:gelb'));
                    PrintXY(77,8,gx('340:grün'));
                    RahmenXY(1,8,80,8,1,0,0);
                    PrintNr:=10;
                  end;
              PrintXY( 1,-1,cxPI+GetPiKey(MerkSatz.PiDat,MerkSatz.PiLfd));
              PrintXYR(17,-1,Stri(MerkSatz.KuNr));
              PrintXY(19,-1,Copy(Strip(KuSatz.Firma)+' '+Strip(KuSatz.Zusatz1),1,46));
              PrintXY(63,-1,Strip(MerkSatz.Land));
              case MerkSatz.Erg of
               3 : PrintXY(68,-1,' X');  //##
               2 : PrintXY(72,-1,' X');  //##
               1 : PrintXY(77,-1,' X');  //##
              end;
              if MerkSatz.Erg in [1,2,3] then AnzArr[MerkSatz.Erg]:=AnzArr[MerkSatz.Erg]+1;
              PrintNewline;
              z:=z+1;
            end;
        end;
        procedure EineExcelZeile;
        var st : astring;
        begin
          st:=cxPI+GetPiKey(MerkSatz.PiDat,MerkSatz.PiLfd)+';'+
              Stri(MerkSatz.KuNr)+';'+Strip(KuSatz.Firma)+' '+Strip(KuSatz.Zusatz1)+';'+
              //Strip(KuSatz.LandKz)+';'+
              Strip(MerkSatz.Land)+';';
          case MerkSatz.Erg of
           1 : st:=st+'0;0;1;';
           2 : st:=st+'0;1;0;';
           3 : st:=st+'1;0;0;';
          end;
          st:=st+#13#10;
          fsExcel.Write(st[1],Length(st));
          ze:=ze+1;
        end;
        procedure Einzelauswertung(aFlag:boolean);
        var i,j,k,kk,KuNr : integer;
            b : boolean;
            st : astring;
        begin
          for kk:=0 to 2 do
            begin
              case kk of
                 1 : KuNr:=ProbenSatz.KundenNummer1;
                 2 : KuNr:=ProbenSatz.KundenNummer2;
                else KuNr:=ProbenSatz.KundenNummer0;
              end;
              b:=false;
              if KuNr>0
                 then
                   begin
                     b:=mxKu=0;
                     for i:=1 to mxKu do if KuNr=KuArr[i] then b:=true;
                   end;
              if b
               then
                 begin
                   for i:=1 to MaxPruefAuftrag do
                     if (ProbenSatz.PruefAuftrag[i].FuerKunde=kk) and
                        (ProbenSatz.PruefAuftrag[i].Art>0)
                       then
                         begin
                           if aFlag
                             then GetArPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz)
                             else GetPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz);
                           if PrSatz.Status in [1,2]  // druckbar oder fertig gedruckt
                             then
                               begin
                                 st:=Stri(ProbenSatz.PruefAuftrag[i].Art);
                                 //trace(Stri(KuNr)+' a='+st+'  '+datumstri(PrSatz.PiDat)+'-'+Stri(PrSatz.PiLfd));
                                 st:=Rights('000000000'+st,Length(AnArt));
                                 j:=1;
                                 for k:=1 to Length(AnArt) do
                                   if (AnArt[k]<>'?') and (st[k]<>AnArt[k]) then j:=0;
                                 if j=1
                                   then
                                     begin
                                       if PrSatz.GesamtErgebnis in [1,2,3]
                                         then
                                           begin
                                             MerkSatz.PiDat:=PrSatz.PiDat;
                                             MerkSatz.PiLfd:=PrSatz.PiLfd;
                                             MerkSatz.KuNr:=Kunr;
                                             MerkSatz.Erg:=PrSatz.GesamtErgebnis;
                                             MerkSatz.Land:=Probensatz.HerkunftslandKz;
                                             Getkunde(Merksatz.KuNr, KuSatz);               //MD 28.07.2011
                                             if (Length(Strip(MerkSatz.Land)) = 0) or (Strip(MerkSatz.Land) = '_') then Merksatz.Land := KuSatz.LandKz;   //MD 28.07.2011
                                             ms.Write(MerkSatz,Sizeof(MerkSatz));
                                           end;
                                     end;
                               end;
                         end;
                 end;
            end;
        end;
    begin
      VonJahr:=Vali(Copy(DatumStri(VonPi),7,4));
      BisJahr:=Vali(Copy(DatumStri(BisPi),7,4));
      if VonJahr<2000 then VonJahr:=2000;
      if BisJahr>2050 then BisJahr:=2050;

      VonMon:=GetMjAusDat(VonPi);
      BisMon:=GetMjAusDat(BisPi);
      if VonMon<GetMJ(1,2011) then VonMon:=GetMJ(1,2011);
      if BisMon>GetMJ(12,2050) then BisMon:=GetMJ(12,2050);

      Application.CreateForm(TInfoTextanzeige,Info);
      ms:=TMemorystream.Create;
      z:=0; ze:=0;
      Clear(AnzArr,Sizeof(AnzArr));
      for mj:=VonMon to BisMon do
        if ArchivExists(mj)
          then
            begin
              zz:=0;
              OpenArchiv(mj);
              Info.SetMax(ArProbPiVz.Anzahl div 32,gx('341:Das Archiv wird durchsucht...')+GiveMonatStr(mj));
              ArPruefVz.SetQuickFlag(true);
              ArProbPiVz.FirstStr(keyst,kn,found);
              while found do
                begin
                  zz:=zz+1;
                  if (zz and $1f)=$1f then Info.Up;
                  LoadArProbe(kn,ProbenSatz);
                  if (ProbenSatz.PIDat>=VonPi) and (ProbenSatz.PiDat<=BisPi)
                    then Einzelauswertung(true);
                  ArProbPiVz.NextStr(Keyst,kn,found);
                end;
              ArPruefVz.SetQuickFlag(false);
              Info.Up;
            end;


      Info.SetMax(ProbPiVz.Anzahl div 32,gx('343:Die Liste wird vorbereitet...'));
      zz:=0;
      ProbPiVz.FirstStr(keyst,kn,found);
      while found do
        begin
          zz:=zz+1;
          if (zz and $1f)=$1f then Info.Up;
          LoadProbe(kn,ProbenSatz);
          if (ProbenSatz.PIDat>=VonPi) and (ProbenSatz.PiDat<=BisPi)
            then Einzelauswertung(false);
          ProbPiVz.NextStr(Keyst,kn,found);
        end;
      Info.Up;
      if (DruckArt and 2)>0
        then
          begin
            ms.Position:=0;
            while ms.Position<ms.Size do
              begin
                ms.Read(MerkSatz,Sizeof(MerkSatz));
                sn:=KundenNrVz.ReadInt(MerkSatz.KuNr);
                LoadKunde(sn,KuSatz);
                EineExcelZeile;
              end;
          end;
      Info.Free;
      if (DruckArt and 1)>0
        then
            begin
              Clear(AnzArr,Sizeof(AnzArr));
              ms.Position:=0;
              while ms.Position<ms.Size do
                begin
                  ms.Read(MerkSatz,Sizeof(MerkSatz));
                  sn:=KundenNrVz.ReadInt(MerkSatz.KuNr);
                  LoadKunde(sn,KuSatz);
                  EineDruckZeile;
                end;
              if Drucker.PrintNr>0
               then
                with Drucker do
                  begin
                    RahmenXY(1,PrintNr,80,PrintNr,4,0,0);
                    PrintXY(1,-1,' '+Stri(z)+gx('344: Analysen'));
                    PrintXYR(70,-1,Stri(AnzArr[3]));
                    PrintXYR(75,-1,Stri(AnzArr[2]));
                    PrintXYR(80,-1,Stri(AnzArr[1]));
                    PrintNewpage;
                  end;
            end
        else
          begin
            Clear(AnzArr,Sizeof(AnzArr));
            z:=0;
            ms.Position:=0;
            while ms.Position<ms.Size do
              begin
                ms.Read(MerkSatz,Sizeof(MerkSatz));
                if MerkSatz.Erg in [1,2,3] then AnzArr[MerkSatz.Erg]:=AnzArr[MerkSatz.Erg]+1;
                z:=z+1;
              end;
            WinClr(gx('345:Statistik rot/gelb/grün'));
            WinSet(Stri(z)+gx('346: Analysen ')+AnArt+gx('347: ausgewertet, davon waren'));
            WinSet(Stri(AnzArr[3])+gx('348: rot,'));
            WinSet(Stri(AnzArr[2])+gx('349: gelb,'));
            WinSet(Stri(AnzArr[1])+gx('350: grün.'));
            WinShowIcon(0,1,i);
          end;
    end;
begin
  if CheckZugriffT(127)=false then exit;
  Application.CreateForm(TDruckFrage,Prg);
  Prg.Init(6);
  if Prg.ShowModal<>mrOk
    then begin Prg.Free; exit; end;
  VonPi:=DatumVali(FormDatum(Prg.VonDat6.Text));
  BisPi:=DatumVali(FormDatum(Prg.BisDat6.Text));
  if BisPi=0 then BisPi:=DatumVali(Datum);
  SofortDruck:=Prg.CheckDrucker.Checked=false;
  AnArt:=NoBlank(Prg.Analysenr6.Text);
  Clear(KuArr,Sizeof(KuArr)); mxKu:=0;
  for i:=0 to Prg.KuNr6.Lines.Count-1 do
    if ValNr(Prg.KuNr6.Lines[i])>0
      then begin mxKu:=mxKu+1; KuArr[mxKu]:=ValNr(Prg.KuNr6.Lines[i]); end;
  xfn:=Strip(Prg.ExcelName6.Text);
  fsExcel:=nil;
  DruckArt:=0;
  if Prg.DruckBox6.Checked then DruckArt:=DruckArt or 1;
  if Prg.ExcelBox6.Checked then DruckArt:=DruckArt or 2;
  Prg.Free;
  if Length(AnArt)=0 then begin ZurInfo(gx('352:Keine Analysenart angegeben')); exit; end;
  if BisPi<VonPi then exit;
  if BisPi=0 then BisPi:=DatumVali('31.12.2050');
  if VonPi=0 then VonPi:=DatumVali('01.01.1980');


  if (DruckArt and 1)>0
    then
      begin
        Drucker:=TDru.Create();
        Drucker.Reset(0);
        Drucker.Titel:=gx('353:Auswertung');
      end;
  if (DruckArt and 2)>0
    then
      begin
        if xfn='' then xfn:='AUSWERT.TXT';   //##
        fsExcel:=TFileStream.Create(xfn,fmOpenWrite or fmCreate or fmShareExclusive);
        fsExcel.Size:=0;
        st:=gx('354:PiNr;KuNr;Kunde;Herkunftsland;rot;gelb;gruen;')+#13#10;
        fsExcel.Write(st[1],Length(st));
      end;
  Auswertung;
  if (DruckArt and 2)>0
    then fsExcel.Free;
  if (DruckArt and 1)>0
    then
      begin
        if Drucker.PrintPageNr>0
          then begin if SofortDruck then Drucker.Print else Drucker.Preview; end
          else Drucker.NoPrint;
        Drucker.Free;
      end;

end;

procedure TMain.DefinitionvonzustzlichenErgebnistexten1Click(Sender: TObject);
var Prg : TDefErgTextAuswahl;
begin
  if CheckZugriffT(36)=false then exit;
  Application.CreateForm(TDefErgTextAuswahl,Prg);
  Prg.Run;
end;

//MD 05.01.2012 Beginn
procedure TMain.E1Click(Sender: TObject);
var Prg : TAuswertFrage;
begin
  if CheckZugriffT(117)=false then exit;
  Application.CreateForm(TAuswertFrage,Prg);
  Prg.Init(12);
end;
//MD 05.01.2012 Ende

//MD 20.09.2011 Beginn
procedure TMain.EinenodermehrereDatenstzeauslesen1Click(Sender: TObject);
begin
  MehrereDatensaetzeAuslesen();
end;

procedure TMain.EinenodermehrereDatenstzeeinlesen1Click(Sender: TObject);
begin
  MehrereDatensaetzeEinfuegen();
end;


procedure TMain.EineodermehrerePBNummernnachtragen1Click(Sender: TObject);
begin
   MehrerePB_NummerNachtragen();
end;

procedure TMain.Einzeldatensatzauslesen1Click(Sender: TObject);
var snr, fp2, fp : integer;
    Pruefsatz : PruefType;
    Probensatz : ProbenType;
    fs : TFilestream;
    mj : TmonatJahr;
begin
  //XF 05.05.2015 Beginn. Nicht in c:\ sondern in c:\temp
  //fs:=TFilestream.Create('C:\PROB.TMP',fmOpenReadWrite or fmCreate or fmShareDenyNone);
  fs:=TFilestream.Create('C:\TEMP\PROB.TMP',fmOpenReadWrite or fmCreate or fmShareDenyNone);
  //XF 05.05.2015 Ende
  fs.Size:=0;
  mj:=GetMonatJahr(InputBox('Probendaten auslesen','Welcher Monat (0=aktuell) ?',''));
  if mj>0 then if ArchivExists(mj)=false then begin ZurInfo('Archiv ex. nicht'); exit; end;
  if mj>0
    then begin OpenArchiv(mj); fp:=fArProben; fp2:=fArPruef; end
    else begin fp:=fProben; fp2:=fPruef; end;

  repeat
    snr:=Vali(InputBox('Einzeldatensatz auslesen','Welche Proben-Satznr auslesen?',''));
    if snr>0
      then
        begin
          fSeek(fP,snr);
          fRead(fP,ProbenSatz);
          fs.Write(ProbenSatz,Sizeof(ProbenSatz));
        end;
  until snr=0;
  fs.Free;
  //XF 05.05.2015 Beginn. Nicht in c:\ sondern in c:\temp
  //fs:=TFilestream.Create('C:\PRUF.TMP',fmOpenReadWrite or fmCreate or fmShareDenyNone);
  fs:=TFilestream.Create('C:\TEMP\PRUF.TMP',fmOpenReadWrite or fmCreate or fmShareDenyNone);
  //XF 05.05.2015 Ende
  fs.Size:=0;
  repeat
    snr:=Vali(InputBox('Einzeldatensatz auslesen','Welche Prüf-Satznr auslesen?',''));
    if snr>0
      then
        begin
          fSeek(fP2,snr);
          fRead(fP2,PruefSatz);
          fs.Write(PruefSatz,Sizeof(PruefSatz));
        end;
  until snr=0;
  fs.Free;
end;

procedure TMain.MehrereDatensaetzeAuslesen();
const
   cOrdner = 'C:\TEMP\';
var
  mPiListe : TStringlistEx;
  mProbeDestFile:  TFilestream;
  mPruefDestFile:  TFilestream;
  I, j, mPruefSatzNr, mPruefsatzFile: integer;
  mPruefSatz: PruefType;
  mProbe : TProbe;
  s : string;
  mInfo : TStringlistEx;
  mAnzOk : Integer;
  mAnzFehler : Integer;
begin
  if not FileExist(cOrdner + 'AuslesePI.txt') then
  begin
    LadisMessage(cOrdner + 'AuslesePI.txt ist nicht vorhanden!');
    exit;
  end;

  mAnzOk := 0;
  mAnzFehler := 0;
  mInfo := TStringlistEx.Create;
  mPiListe := TStringlistEx.Create;
  mProbe := TProbe.Create();
  try
    mPiListe.Duplicates := TDuplicates.dupIgnore;
    mPiListe.Sorted := true;

    mPiListe.LoadFromFile(cOrdner + 'AuslesePI.txt');
    for I := 0 to mPiListe.Count-1 do
    begin
      s := Trim(mPiListe[i]);
      if (s = '') then
        continue;

      if (not mProbe.LoadProbe(s)) then
      begin
        mInfo.Add('PI'+ s + ' -> Nicht gefunden!');
        Inc(mAnzFehler);
        continue;
      end;

      mProbeDestFile :=TFilestream.Create(cOrdner + 'PROB '+s+'_'+IntToStr(mProbe.MonatJahr)+'.TMP',fmOpenReadWrite or fmCreate or fmShareDenyNone);
      try
        try
          mProbeDestFile.Write(mProbe.LadisProbe,Sizeof(mProbe.LadisProbe));
          mInfo.Add(Format('PI%s -> OK',[s]));
        except
          on E : Exception do
          begin
            mInfo.Add('PI' + s);
            mInfo.Add(E.Message);
            mInfo.Add('');
          end;
        end;
      finally
        mProbeDestFile.Free;
      end;

      mPruefDestFile :=TFilestream.Create(cOrdner + 'PRUF '+s+'_'+IntToStr(mProbe.MonatJahr)+'.TMP',fmOpenReadWrite or fmCreate or fmShareDenyNone);
      try
        for j:=1 to Length(mProbe.LadisProbe.PruefAuftrag)-1 do
        begin
          try
            if mProbe.LadisProbe.PruefAuftrag[j].Art > 0 then
            begin
              if mProbe.MonatJahr = 0 then
              begin
                mPruefSatzNr := PruefVz.ReadStr(GetPruefKey(mProbe.LadisProbe.PiDat,mProbe.LadisProbe.PiLfd,j));
                mPruefsatzFile := fPruef;
              end
              else
              begin
                mPruefSatzNr :=ARPruefVz.ReadStr(GetPruefKey(mProbe.LadisProbe.PiDat,mProbe.LadisProbe.PiLfd,j));
                mPruefsatzFile := fArPruef;
              end;

              fSeek(mPruefsatzFile,mPruefSatzNr);
              fRead(mPruefsatzFile,mPruefSatz);
              if (mPruefSatz.Analyseart <> mProbe.LadisProbe.PruefAuftrag[j].Art) then
                raise Exception.CreateFmt('Zeile %d -> Analyse-Nr. sind ungleich! -> Analyse-Nr in PruefAuftrag: %d -> Analyse-Nr in PruefSatz: %d',
                                          [j, mProbe.LadisProbe.PruefAuftrag[j].Art, mPruefSatz.Analyseart]);

              mPruefDestFile.Write(mPruefSatz, Sizeof(mPruefSatz));
              mInfo.Add(Format('PI%s Prüfsatz-Lfdnr: %d -> OK',[s,j]));
            end;
          except
            on E : Exception do
            begin
              Inc(mAnzFehler);
              mInfo.Add('PI' + s + 'LfdNr: '+ IntToStr(j));
              mInfo.Add(E.Message);
              mInfo.Add('');
            end;
          end;
        end;//for
        Inc(mAnzOk);
      finally
        mPruefDestFile.Free;
      end;
    end;//for

    mInfo.Insert(0,FormatDateTime('dd.mm.yyyy hh:nn:ss', now));
    mInfo.Insert(1,Format('Anzahl-Ok: %d',[mAnzOk]));
    mInfo.Insert(2,Format('Anzahl-Fehler: %d',[mAnzFehler]));
    mInfo.SaveToFile(cOrdner + 'Auslesen-Log.txt');
    LadisMessage('Aktion abgeschlossen -> Siehe: '+ cOrdner + 'Auslesen-Log.txt');
  finally
    mProbe.Free;
    mPiListe.Free;
    mInfo.Free;
  end;
end;

//
//XF 29.09.2016 -- Beginn
procedure TMain.PISatzauslesenmitanderePINr1Click(Sender: TObject);
var snr, fp2, fp, numPis : integer;
    Pist, Pbst, PbNeust : astring;
    Pruefsatz : PruefType;
    Probensatz : ProbenType;
    fs : TFilestream;
    mj : TmonatJahr;
begin
  fs:=TFilestream.Create('C:\TEMP\PROB.TMP',fmOpenReadWrite or fmCreate or fmShareDenyNone);
  fs.Size:=0;
  mj:=GetMonatJahr(InputBox('PI-Satz auslesen und Nr. ändern','Welcher Monat (0=aktuell) ?',''));
  if mj>0 then if ArchivExists(mj)=false then begin ZurInfo('Archiv ex. nicht'); exit; end;
  if mj>0
    then begin OpenArchiv(mj); fp:=fArProben; fp2:=fArPruef; end
    else begin fp:=fProben; fp2:=fPruef; end;

  numPis := 0;
  repeat
    snr:=Vali(InputBox('PI-Satz auslesen und Nr. ändern','Welche Proben-Satznr auslesen?',''));
    if snr>0 then
    begin
      fSeek(fP,snr);
      fRead(fP,ProbenSatz);
      repeat
        Pist:='';
        Pist:=Strip(InputBox('PI-Satz auslesen und Nr. ändern','Neue PI-Nummer (10-stellig):',Pist));
        if Vali(Pist)=0 then Pist:='';
      until (Length(Pist) = 10);
      ProbenSatz.PIDat := DatumVali(Copy(Pist,5,2)+'.'+Copy(Pist,3,2)+'.20'+Copy(Pist,1,2));
      ProbenSatz.PILfd := Vali(Copy(Pist,7,4));
      fs.Write(ProbenSatz,Sizeof(ProbenSatz));
      numPis := numPis + 1;
    end;
  until snr=0;
  fs.Free;
  //
  fs:=TFilestream.Create('C:\TEMP\PRUF.TMP',fmOpenReadWrite or fmCreate or fmShareDenyNone);
  fs.Size:=0;
  if (numPis > 1) then Pist := '';
  repeat
    snr:=Vali(InputBox('PI-Satz auslesen und Nr. ändern','Welche Prüf-Satznr auslesen?',''));
    if snr>0 then
    begin
      fSeek(fP2,snr);
      fRead(fP2,PruefSatz);
      repeat
        Pist:=Strip(InputBox('PI-Satz auslesen und Nr. ändern','Neue PI-Nummer (10-stellig):',Pist));
        if Vali(Pist)=0 then Pist:='';
      until (Length(Pist) = 10);
      PruefSatz.PIDat := DatumVali(Copy(Pist,5,2)+'.'+Copy(Pist,3,2)+'.20'+Copy(Pist,1,2));
      PruefSatz.PILfd := Vali(Copy(Pist,7,4));
      fs.Write(PruefSatz,Sizeof(PruefSatz));
    end;
  until snr=0;
  fs.Free;
end;
//XF 29.09.2016 -- Ende
//

procedure TMain.MehrereDatensaetzeEinfuegen();
const
  cOrdner = 'C:\TEMP\';
var
  s: Ansistring;
  mPruefFileName : Ansistring;
  mProbeFileName : string;
  mSuchProbeRec: TSearchRec;
  mSuchPruefRec: TSearchRec;
  mProbeFileStream:  TFilestream;
  mPruefFileStream:  TFilestream;
  mInfo : TStringlistEx;
  mMonatJahr : Integer;
  mProbenSatz: ProbenType;
  mPiListe : TStringlistEx;
  mMonateReorgListe : TStringlistEx;
  mProbensatzFile: integer;
  mPruefsatzFile: integer;
  mProbensatzNr: integer;
  mPruefsatzNr: integer;
  mPruefSatz: PruefType;
  mProbe : TProbe;
  mAnzOk: Integer;
  mAnzFehler: Integer;
  I: Integer;
  mProbeManager: TProbeManager;
  mProbenAnalyse: TProbenAnalyse;
  mProbenListe: TProbenListe;
begin
  if not CheckUniqueUser then
    exit;

  mAnzOk := 0;
  mAnzFehler := 0;
  mMonateReorgListe := TStringlistEx.Create;
  mMonateReorgListe.Sorted := true;
  mMonateReorgListe.Duplicates := TDuplicates.dupIgnore;
  mInfo := TStringlistEx.Create;
  mProbeManager:= TProbeManager.Create();
  mProbenListe:= TProbenListe.Create;
  try
    if (FindFirst(cOrdner + 'PROB*.TMP', faAnyFile, mSuchProbeRec) = 0) then
    begin
      repeat
        try
          mProbeFileName := cOrdner + mSuchProbeRec.Name;
          mPruefFileName := mProbeFileName;
          StrReplace(mPruefFileName,'PROB','PRUF',[]);
          // Beispiel-Dateiname: PROB 2006040002_0
          s := mProbeFileName;
          StrReplace(s,cOrdner + 'PROB','',[]);
          StrReplace(s,'.TMP', '',[]);
          Trim(s);
          s := Copy(s,Pos('_', s) + 1, Length(s));
          if not TryStrToInt(s,mMonatJahr)
          then raise Exception.CreateFmt('Datei: ' + mSuchProbeRec.Name + ' Fehler ->Monat-Jahr  ',[]);

          if mMonatJahr > 0 then
          begin
            mMonateReorgListe.Add(IntToStr(mMonatJahr));
            OpenArchiv(mMonatJahr);
            mProbensatzFile :=fArProben;
            mPruefsatzFile :=fArPruef;
          end
          else
          begin
            mMonateReorgListe.Add('0');
            mProbensatzFile := fProben;
            mPruefsatzFile := fPruef;
          end;

          if (FindFirst(mPruefFileName, faAnyFile, mSuchPruefRec) = 0) then
          begin
            mProbeFileStream := TFilestream.Create(mProbeFileName, fmOpenRead or fmShareDenyNone);
            try
              while mProbeFileStream.Position < mProbeFileStream.Size do
              begin
                mProbeFileStream.Read(mProbenSatz,Sizeof(mProbenSatz));

                if TProbe.StaticProbeExists(GetPiKey(mProbenSatz.PiDat,mProbenSatz.PiLfd))
                then raise Exception.CreateFmt('PI%s ist bereits vorhanden!',[GetPiKey(mProbenSatz.PiDat,mProbenSatz.PiLfd)]);

                InsertIntegerSatz(mProbensatzFile,mProbenSatz.KundenNummer0,mProbensatzNr);

                if mMonatJahr = 0 then
                begin
                  SaveProbe(mProbensatzNr,mProbenSatz);
                  ProbenVz.InsertStr(GetProbenKey(mProbenSatz.KundenNummer0,mProbenSatz.PiDat,mProbenSatz.PiLfd),mProbensatzNr);
                  ProbPiVz.InsertStr(GetPiKey(mProbenSatz.PiDat,mProbenSatz.PiLfd),mProbensatzNr);
                end
                else
                begin
                  SaveArProbe(mProbensatzNr,mProbenSatz);
                  ArProbenVz.InsertStr(GetProbenKey(mProbenSatz.KundenNummer0,mProbenSatz.PiDat,mProbenSatz.PiLfd),mProbensatzNr);
                  ArProbPiVz.InsertStr(GetPiKey(mProbenSatz.PiDat,mProbenSatz.PiLfd),mProbensatzNr);
                end;

                mProbe := TProbe.Create();
                mProbe.LadisProbe := mProbenSatz;
                mProbenListe.Add(mProbe);
                mInfo.Add(Format('PI: %s Probensatz mit Nr: %d geschrieben',[GetPiKey(mProbenSatz.PiDat,mProbenSatz.PiLfd),mProbensatzNr]));
              end;//while
            finally
              mProbeFileStream.Free;
            end;

            try
              mPruefFileStream := TFilestream.Create(mPruefFileName, fmOpenRead or fmShareDenyNone);
              while mPruefFileStream.Position < mPruefFileStream.Size do
              begin
                mPruefFileStream.Read(mPruefSatz,Sizeof(mPruefSatz));
                InsertIntegerSatz(mPruefsatzFile,mPruefSatz.PiDat,mPruefsatzNr);
                fSeek(mPruefsatzFile,mPruefsatzNr);
                fWrite(mPruefsatzFile, mPruefSatz);

                if mMonatJahr = 0
                then PruefVz.InsertStr(GetPiKey(mPruefSatz.PiDat,mPruefSatz.PiLfd),mPruefsatzNr)
                else ArPruefVz.InsertStr(GetPiKey(mPruefSatz.PiDat,mPruefSatz.PiLfd),mPruefsatzNr);

                mInfo.Add(Format('PI: %s Prüfsatz mit Nr: %d geschrieben',[GetPiKey(mProbenSatz.PiDat,mProbenSatz.PiLfd),mPruefsatzNr]));
              end;//while
            finally
              mPruefFileStream.Free;
            end;

            Inc(mAnzOk);
          end;//if
        except
          on E : Exception do
          begin
            Inc(mAnzFehler);
            mInfo.Add(E.Message);
          end;
        end;
      until FindNext(mSuchProbeRec) <> 0;
    end;//if

    if (mAnzOk > 0) then
    begin
      for I := 0 to mMonateReorgListe.Count-1 do
      begin
        TryStrToInt(mMonateReorgListe[i],mMonatJahr);
        if mMonatJahr = 0 then
          Reorganisieren(gProgrammStartZeitpunkt,
                         false,
                         false,
                         false,
                         nil // TMessageReceiverPrc
                         )
        else
        begin
          OpenArchiv(mMonatJahr);
          // Gab es behobene Fehler bei der Reorganisation?
          if not calls.ArchivReorganisieren(gProgrammStartZeitpunkt) then
            // Es gab behobene Fehler bei der Reorganisation.
            // Nochmal reorganisieren.
            calls.ArchivReorganisieren(gProgrammStartZeitpunkt);
        end;
      end;
    end;
    // DB-Daten der Proben neu anlegen
    mProbeManager.ProbenNeuAnlegen(mProbenListe);
    mInfo.Insert(0,FormatDateTime('dd.mm.yyyy hh:nn:ss', now));
    mInfo.Insert(1,Format('Anzahl-Ok: %d',[mAnzOk]));
    mInfo.Insert(2,Format('Anzahl-Fehler: %d',[mAnzFehler]));
    mInfo.SaveToFile(cOrdner + 'Einlesen-Log.txt');
    LadisMessage('Aktion abgeschlossen! -> Siehe: '+ cOrdner + 'Einlesen-Log.txt');
  finally
    mProbenListe.Free;
    mProbeManager.Free;
    mInfo.Free;
    mMonateReorgListe.Free;
  end;
end;

procedure TMain.MehrereDatenstzeausPruef1Click(Sender: TObject);
var
  mArchivMj, i: integer;
  mListForm: TListForm;
  mSatzNrList: TStringlist;
begin
  mArchivMj:=GetMonatJahr(InputBox('Datensätze löschen','In welchem Archiv (0=lfd)?',''));
  if (mArchivMj > 0) then
  begin
    if ArchivExists(mArchivMj)=false then
    begin
      ZurInfo('Archiv '+GiveMonatStr(mArchivMj)+' ex. nicht.');
      exit;
    end
    else OpenArchiv(mArchivMj);
  end;//if


  mListForm:= TListForm.Create(Application);
  try
    try
      mSatzNrList:= TStringlist.Create;
      mSatzNrList.LoadFromFile(NormDirVz+'\SatzNr-Doppelte-Pruefsaetze.txt');
      for I := 0 to mSatzNrList.Count - 1 do
        mListForm.JvListBox1.AddItem(mSatzNrList[i],nil);
    finally
      mSatzNrList.Free;
    end;


    mListForm.ExecuteProc :=  procedure(aListbox: TJvListBox)
                              var
                                i, mSatzNr: integer;
                              begin
                                for I := 0 to aListbox.Count - 1 do
                                begin
                                  if not TryStrToInt(aListBox.Items[i], mSatzNr) then
                                    continue;

                                  if mArchivMJ=0 then
                                  begin
                                    if NetLock(fPruef,mSatzNr,0)=false then
                                      continue;

                                    try
                                      Deletedatensatz(fPruef, mSatzNr);
                                    finally
                                      NetUnlock(fPruef,mSatzNr,0)
                                    end;
                                  end else
                                  begin
                                    if NetLock(fArPruef,mSatzNr,0)=false then
                                      continue;

                                    try
                                      Deletedatensatz(fArPruef, mSatzNr);
                                    finally
                                      NetUnlock(fArPruef,mSatzNr,0)
                                    end;
                                  end;//if
                                end;//for
                              end;
    mListForm.ShowModal;
  finally
    mListForm.Free;
  end;
end;

procedure TMain.Einzeldatensatzeinfgen1Click(Sender: TObject);
 var snr, fp, fp2 : integer;
    Pruefsatz : PruefType;
    Probensatz : ProbenType;
    fs : TFilestream;
    mj : TmonatJahr;
    neueNummer : integer;                                                       //XF 22.09.2014
    chkAnalyseart: integer;                                                     //XF 21.05.2015
    neueAnalyseart: integer;                                                    //XF 21.05.2015
begin
  //XF 05.05.2015 Beginn. Nicht in c:\ sondern in c:\temp
  //fs:=TFilestream.Create('C:\PROB.TMP',fmOpenReadWrite or fmShareDenyNone);
  fs:=TFilestream.Create('C:\TEMP\PROB.TMP',fmOpenReadWrite or fmShareDenyNone);
  //XF 05.05.2015 Ende
  fs.Position:=0;

  mj:=GetMonatJahr(InputBox('Probendaten einlesen','Welcher Monat (0=aktuell) ?',''));
  if mj>0 then if ArchivExists(mj)=false then begin ZurInfo('Archiv ex. nicht'); exit; end;
  //
  //XF 22.09.2014 -- Beginn -- Eine neue PI-Nummer
  neueNummer:=vali(InputBox('Neue Nummer ersetzen','Welche Nummer (z.B. 0125; 0=dieselbe) ?',''));
  if neueNummer<0 then begin exit; end;
  //XF 22.09.2014 -- Ende
  //
  //XF 21.05.2015 -- Beginn -- Check Analysearten
  chkAnalyseart:=vali(InputBox('Check Analysearten','Check Analysearten (0=no; 1=JA) ?',''));
  if chkAnalyseart<0 then chkAnalyseart:=0;
  //XF 21.05.2015 -- Ende
  //
  if mj>0
    then begin OpenArchiv(mj); fp:=fArProben; fp2:=fArPruef; end
    else begin fp:=fProben; fp2:=fPruef; end;

  while fs.Position<fs.Size do
    begin
      fs.Read(ProbenSatz,Sizeof(ProbenSatz));
      //
      //XF 22.09.2014 -- Beginn
      if neueNummer>0 then
      begin
        ProbenSatz.Abgeschlossen := 0;
        ProbenSatz.PILfd := Word(neueNummer);
      end;
      //XF 22.09.2014 -- Ende
      //
      InsertIntegerSatz(fP,ProbenSatz.KundenNummer0,snr);
      if mj=0
        then
          begin
            SaveProbe(snr,ProbenSatz);
            ProbenVz.InsertStr(GetProbenKey(ProbenSatz.KundenNummer0,ProbenSatz.PiDat,ProbenSatz.PiLfd),snr);
            ProbPiVz.InsertStr(GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd),snr);
          end
        else
          begin
            SaveArProbe(snr,ProbenSatz);
            ArProbenVz.InsertStr(GetProbenKey(ProbenSatz.KundenNummer0,ProbenSatz.PiDat,ProbenSatz.PiLfd),snr);
            ArProbPiVz.InsertStr(GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd),snr);
          end;
    end;
  fs.Size:=0;
  fs.Free;

  //XF 05.05.2015 Beginn. Nicht in c:\ sondern in c:\temp
  //fs:=TFilestream.Create('C:\PRUF.TMP',fmOpenReadWrite or fmShareDenyNone);
  fs:=TFilestream.Create('C:\TEMP\PRUF.TMP',fmOpenReadWrite or fmShareDenyNone);
  //XF 05.05.2015 Ende
  fs.Position:=0;
  while fs.Position<fs.Size do
    begin
      fs.Read(PruefSatz,Sizeof(PruefSatz));
      //XF 22.09.2014 -- Beginn
      if neueNummer>0 then
      begin
        PruefSatz.PILfd := Word(neueNummer);
      end;
      //XF 22.09.2014 -- Ende
      //XF 21.05.2015 Begin
      if chkAnalyseart=1 then
      begin
        neueAnalyseart:=vali(InputBox('PI ...'+stri(PruefSatz.PiLfd)+' Zeile #'+stri(PruefSatz.ULfd),'Neue Analyseart (0=gleiche)?',stri(PruefSatz.Analyseart)));
        if neueAnalyseart<=0
          then neueAnalyseart:=PruefSatz.Analyseart;
        PruefSatz.Analyseart:=neueAnalyseart;
      end;
      //XF 21.05.2015 Ende
      InsertIntegerSatz(fP2,PruefSatz.PiDat,snr);
      fSeek(fP2,snr);
      fWrite(fP2,PruefSatz);
      if mj=0
        then
           PruefVz.InsertStr(GetPiKey(PruefSatz.PiDat,PruefSatz.PiLfd),snr)
        else
           ArPruefVz.InsertStr(GetPiKey(PruefSatz.PiDat,PruefSatz.PiLfd),snr);

    end;
  fs.Size:=0;
  fs.Free;
end;


procedure TMain.ErstellefehlendeProbenausDBDaten1Click(Sender: TObject);
begin
  if not prpDevMode
  then begin
    LadisMessage('Diese Funktion ist noch nicht fertig!');
    exit;
  end;//if
  TProbeManager.StaticAdd_ProbePruefauftrag_Exc_ProbeEx(now);
//  TProbeManager.StaticErstelleProbenAusDB_Daten;
end;

procedure TMain.ErzeugeXMLTestImportDaten1Click(Sender: TObject);
var
  mImportTestData: TXmlImportTestData;
  mMaxDatum: TDateTime;
  mMinDatum: TDateTime;
begin
  mMaxDatum := now;
  mMinDatum := mMaxDatum;
  mImportTestData:= TXmlImportTestData.Create( mMaxDatum,
                                               mMinDatum,
                                               5, // aMaxAnzahlPIproTag,
                                               5 , // aMaxAnzahlAnalysePerPI:
                                               'Test-Daten', // Dateiname
                                               now // aErzeugtAm: TDatetime
                                               );
  try
    mImportTestData.DoErzeugeTestData();
  finally
    mImportTestData.Free;
  end;
end;

procedure TMain.est1Click(Sender: TObject);
var
  mStruktur: TStruktur;
  mStrukturData: TStrukturData;
begin
  if not CheckZugriff(279)
  then begin
    LadisMessage(cKeineBerechtigung + ' (279)!');
    exit;
  end;

//  TLafaktuExportForm.StaticShowForm();

  TKundeManager.StaticExport;
//  mStrukturData:= TStrukturData.Create(nil);
//  mStruktur:= TStruktur.Create(mStrukturData);
//  try
//    mStruktur.InitStrukturEx()
//  finally
//     mStruktur.Free;
//     mStrukturData.Free;
//  end;

//    TLafaktuManager.StaticDoExport(CurrentConString,
//                                   //  2019,2019,
//                                   2020,yearof(now),
//                                   true // Mit Info
//                                   );
//    TLafaktuManager.StaticShowBelege();


end;

procedure TMain.est2Click(Sender: TObject);
var
  mLadisProgressForm: TLadisProgressForm;
begin
  if not CheckZugriff(282)
  then begin
    LadisMessage(cKeineBerechtigung + ' (282)!');
    exit;
  end;

//  TLadisProgressForm.StaticShowProgressTripleNoNoMemo('Test-Caption',
//                                                      10,
//                                                      10,
//                                                      10,
//                                                      'Test-aCaptionTop1',
//                                                      'Test-aCaptionTop2',
//                                                      'Test-aCaptionTop3',
//                                                      'Test-aCaptionBottom1',
//                                                      'Test-aCaptionBottom2',
//                                                      'Test-aCaptionBottom3',
//                                                      true, // aShowButton
//                                                      true, // aAutoClose
//                                                      false, // aResizeable
//                                                      true, // aFreeOnClose
//                                                      '', // aButtonCaption
//                                                      // TLadisProgressAction
//                                                      procedure(aLadisProgressForm: TLadisProgressForm)
//                                                      var
//                                                      I,j,k: Integer;
//                                                      begin
//                                                          aLadisProgressForm.Show;
//                                                          Application.ProcessMessages;
//                                                          for I := 0 to aLadisProgressForm.ProgressBar1.Max
//                                                          do begin
//                                                            aLadisProgressForm.ProgressBar1.StepBy(1);
//                                                            aLadisProgressForm.Memo.Lines.Add(Format('Level 1: %d ',[i]));
//                                                            Application.ProcessMessages;
//                                                            if aLadisProgressForm.Abbruch
//                                                            then break;
//                                                            aLadisProgressForm.ProgressBar2.Position := 0;
//                                                            for j := 0 to aLadisProgressForm.ProgressBar2.Max
//                                                            do begin
//                                                              aLadisProgressForm.ProgressBar2.StepBy(1);
//                                                              aLadisProgressForm.Memo.Lines.Add(Format('Level 2: %d ',[j]));
//                                                              Application.ProcessMessages;
//                                                              if aLadisProgressForm.Abbruch
//                                                              then break;
//                                                              aLadisProgressForm.ProgressBar3.Position := 0;
//                                                              for k := 0 to aLadisProgressForm.ProgressBar3.Max
//                                                              do begin
//                                                                aLadisProgressForm.ProgressBar3.StepBy(1);
//                                                                aLadisProgressForm.Memo.Lines.Add(Format('Level 3: %d ',[k]));
//                                                                Application.ProcessMessages;
//                                                                if aLadisProgressForm.Abbruch
//                                                                then break;
//                                                                Sleep(50);
//                                                              end;
//                                                            end;
//                                                          end;
//                                                      end
//                                                      );

  TMailManager.StaticShowVersandMailBCC;
end;

procedure TMain.EvalPerformanceInfo1Click(Sender: TObject);
var
  mOk: Boolean;
  s : string;
  mIntWert : integer;
  mEingabenListe: TIntegerList;
  mHeute : TDateTime;
begin
  if CheckZugriffT(278)=false
  then exit;

  mHeute := now;
  mEingabenListe:= TIntegerList.Create;
  try
    repeat
      s := '';
      if(mEingabenListe.Count = 0)
      then mOk := Dialogs.InputQuery('Start-Jahr', Format('Jahr von 2019 bis %d sind erlaubt',[DateUtils.YearOf(mHeute)]), s)
      else mOk := Dialogs.InputQuery('Start-Monat', 'Monat - Eingabe von 1 bis 12 ist erlaubt', s);

      if not mOk
      then exit;

      if ((Trim(s) = '')
      or(not TryStrToInt(s,mIntWert)))
      then begin
        if(mEingabenListe.Count = 0)
        then LadisMessage('Das Jahr ist ungültig!')
        else LadisMessage('Der Monat ist ungültig!');
        continue;
      end;

      if((mEingabenListe.Count = 0)and(not Math.InRange(mIntWert,2019,DateUtils.YearOf(mHeute))))
      then begin
        LadisMessage('Das Jahr ist ungültig!');
        continue;
      end;

      if((mEingabenListe.Count > 0)and(not Math.InRange(mIntWert,1,12)))
      then begin
        LadisMessage('Der Monat ist ungültig!');
        continue;
      end;

      mEingabenListe.Add(mIntWert);
    until (mEingabenListe.Count >= 2);

    TPerformanceInfoData.StaticEvalData(mEingabenListe[0],
                                        mEingabenListe[1]);
  finally
    mEingabenListe.Free;
  end;
end;

//MD 20.09.2011 Ende

procedure TMain.ExcelausgabefrSchwermetalle1Click(Sender: TObject);
var Prg : TAuswertFrage;
    ListNr : integer;
begin
  if CheckZugriffT(117)=false then exit;
  ListNr:=6;
  Application.CreateForm(TAuswertFrage,Prg);
  Prg.Init(ListNr);   // neue Statistik ab 17.06.2008
end;

procedure TMain.ExcelAusgabeListeeinerwhlbarenAnalyse1Click(Sender: TObject);
var Prg : TAuswertFrage;
    ListNr : integer;
begin
  if CheckZugriffT(117)=false then exit;
  ListNr:=5;
  if Sender=ExcelAusgabeListeeinerwhlbarenAnalyse2 then ListNr:=7; // 28.08.2009 Linkogel
  Application.CreateForm(TAuswertFrage,Prg);
  Prg.Init(ListNr);   // neue Statistik ab 17.06.2008
end;

procedure TMain.DatenCheck1Click(Sender: TObject);
var
  mDatum: TDateTime;
  mPiStr: string;
begin
//  if not CheckFreigabe
//  then exit;

  // Default für Kalender
  mDatum := IncDay(now - 30);
  if TDatumForm.StaticSelectDatumScreenCenter(mDatum,'Ab Datum')
  then begin
    mPiStr := TProbe.StaticDateToPI(mDatum);
    TProbeManager.StaticCheckPI(mPiStr,
                                procedure(aPI_List: TStringList)
                                begin
                                  TLadisProgressForm.StaticShowProgressSingle(Format('Prüfe, ob %d Proben ab PI%s geladen werden können',[aPI_List.Count,mPiStr]),
                                                                              aPI_List.Count,
                                                                              'Prüfe PI',
                                                                              '', // aCaptionBottom1
                                                                              true, // aShowListbox,
                                                                              true, //aListboxScrollbars
                                                                              true, // aShowButton
                                                                              false, // aAutoClose
                                                                              true, // aResizeable
                                                                              true, // aFreeOnClose
                                                                              '', // aButtonCaption
                                                                              //TListboxItemLeftClick
                                                                              procedure(aLadisProgressForm: TLadisProgressForm; aListItemIndex: integer; const aListBoxItem: string)
                                                                              var
                                                                                s : string;
                                                                                mPI64: int64;
                                                                              begin
                                                                                s := JclStrings.StrKeepChars(aListBoxItem, Typen.cZiffern);
                                                                                if TryStrToInt64(s,mPI64)
                                                                                then PostMessage( Application.MainFormHandle,cOnShowProbe,mPI64,0)
                                                                                else LadisMessage(Format('PI nicht aus Listen-Eintrag "%s" erkannt!',[aListBoxItem]));
                                                                              end,
                                                                              // TLadisProgressOnCloseClick
                                                                              procedure(aLadisProgressForm: TLadisProgressForm)
                                                                              begin
                                                                                aLadisProgressForm.Close;
                                                                              end,
                                                                              // TLadisProgressAction
                                                                              procedure(aLadisProgressForm: TLadisProgressForm)
                                                                              var
                                                                                i, mIndex: Integer;
                                                                                mProbe: TProbe;
                                                                                mPI64: int64;
                                                                              begin
                                                                                // Nach Proben suchen, die nicht abgeschlossen sind, aber jede ihre Analysen
                                                                                mProbe:= TProbe.Create;
                                                                                try
                                                                                  for i := 1 to aPI_List.Count-1
                                                                                  do begin
                                                                                    TryStrToInt64(aPI_List[i], mPI64);
                                                                                    if (mPI64 <= 0)
                                                                                    then continue;

                                                                                    if not mProbe.LoadProbe(aPI_List[i],
                                                                                                            false // ohne Prüfsätze laden
                                                                                                            )
                                                                                    then begin
                                                                                      mIndex := aLadisProgressForm.Listbox.Items.Add(Format('PI %s konnte NICHT geladen werden!',[aPI_List[i]]));
                                                                                      aLadisProgressForm.Listbox.UnselectAll;
                                                                                      aLadisProgressForm.Listbox.Selected[mIndex] := true;
                                                                                    end;//if

                                                                                    aLadisProgressForm.ProgressBar1.StepBy(1);
                                                                                    Application.ProcessMessages;

                                                                                    if aLadisProgressForm.Abbruch
                                                                                    then break;
                                                                                  end;//for

                                                                                  if (aLadisProgressForm.Listbox.Count <= 0)
                                                                                  then aLadisProgressForm.lbBottomPanel1.Caption := 'Alle Proben sind in Ladis vorhanden!'
                                                                                  else if (aLadisProgressForm.Listbox.Count = 1)
                                                                                  then aLadisProgressForm.lbBottomPanel1.Caption := 'Eine Probe ist NICHT in Ladis vorhanden!'
                                                                                  else aLadisProgressForm.lbBottomPanel1.Caption := Format('%d Proben sind NICHT in Ladis vorhanden!',[aLadisProgressForm.Listbox.Count]);

                                                                                  aLadisProgressForm.ProgressBar1.Position := 0;
                                                                                  aLadisProgressForm.InProgress := false;
                                                                                  aLadisProgressForm.btnAktion.Enabled := true;
                                                                                  aLadisProgressForm.btnAktion.Caption := 'Schliessen';
                                                                                finally
                                                                                  mProbe.Free;
                                                                                end;
                                                                              end,// <<< TLadisProgressAction
                                                                              'Versuche PI öffnen', // aListboxHint
                                                                              //TListboxItemRightClick
                                                                              nil
                                                                            );
                                end
                               );
  end;//if
//  TDatenCheck.StaticCheckDaten(1);
end;

procedure TMain.DatenexportAnalysearten1Click(Sender: TObject);     {##}
var i,nr,sn,z : integer;
    found : boolean;
    fn : string;
    fs,fs1,fs2,fs3,fs4 : TFileStream;
    Data : AnalyseType;
    Erg : ErgebnisType;
    Stl : TStringlist;
    procedure cl(more:boolean; st:ansistring; var fs:TFilestream);
    var i : integer;
    begin
      repeat
        i:=Pos('"',st);
        if i>0 then st[i]:=#39;
      until i=0;
      repeat
        i:=Pos(#13,st);
        if i>0 then st[i]:=',';
      until i=0;
//MD 14.12.2011 Beginn
      repeat
        i:=Pos(';',st);
        if i>0 then st[i]:=' ';
      until i=0;
//MD 14.12.2011 Ende
//      st:='"'+st+'"';                                   //MD 14.10.2011 CSV- Datei ohne Anführungszeichen
//      if more then st:=st+',' else st:=st+#13#10;       //MD 14.10.2011 kein Komma sondern Semikolon
      if more then st:=st+';' else st:=st+#13#10;
      fs.Write(st[1],Length(st));
    end;
    procedure clm(st:ansistring); begin cl(true,st,fs); end;
    procedure cle(st:ansistring); begin cl(false,st,fs); end;
    procedure Kopfzeile;
    begin
      clm('Nummer');
      clm('AnzahlWerte');
      clm('Kurztext');
      clm('Oberbegriff');
      clm('LangtextD');
      clm('LangtextE');
      clm('VkPreis1');
      clm('VkPreis2');
      clm('VkPreis3');
      clm('WerteDarstellung');
      clm('ErgebnisDarstellung'); // Ergebnis einfügen
      clm('Deaktiviert');
      clm('ProbenscheinMitSollwert');
      clm('UntersuchungsDauer');
      clm('Akkreditiert');
      clm('ProbenMenge');
      clm('WerteDatei-13');
      clm('AdditionalInfo');
      clm('LaborGruppe');
      clm('GueltigAb');
      clm('PreislisteSelektion');
      clm('MaxRabatt');
      clm('Kostenstelle1');
      clm('Anteil1');
      clm('Kostenstelle2');
      clm('Anteil2');
      clm('Kostenstelle3');
      clm('Anteil3');
      clm('Kostenstelle4');
      clm('Anteil4');
      clm('Kostenstelle5');
      clm('Anteil5');
      clm('ErgebnisKürzel');
      clm('Erg-allg-D');
      clm('Erg-grün-D');
      clm('Erg-gelb-D');
      clm('Erg-rot-D');
      clm('Erg-allg-E');
      clm('Erg-grün-E');
      clm('Erg-gelb-E');
      clm('Erg-rot-E');
      clm('UAV');                                                               //MD 14.12.2011
      clm('Unterauftragnehmer');                                                //MD 14.12.2011
      clm('Struktur1'); //MD 14.10.2011
      clm('Struktur2'); //MD 14.10.2011
      clm('Struktur3'); //MD 14.10.2011
      clm('Struktur4'); //MD 14.10.2011
      clm('Struktur5'); //MD 14.10.2011
      cle('--');

      cl(true,'Nummer',fs1);
      cl(true,'BezeichnungD',fs1);
      cl(true,'BezeichnungE',fs1);
      cl(true,'MinWertGruen',fs1);
      cl(true,'MaxWertGruen',fs1);
      cl(true,'MinWertGelb',fs1);
      cl(true,'MaxWertGelb',fs1);
      cl(true,'MaxWertNn',fs1);
      cl(true,'MaxWertNb',fs1);
      cl(true,'Einheit',fs1);
      cl(true,'dp',fs1);
      cl(true,'Methode',fs1);
      cl(true,'FixListe',fs1);
      cl(true,'VarListe',fs1);
      cl(true,'WertListe',fs1);
      cl(false,'Format',fs1);

      cl(true,'Nummer',fs2);
      cl(false,'Einwaage',fs2);

      cl(true,'Nummer',fs3);
      cl(false,'Notizen',fs3);

      cl(true,'Nummer',fs4);
      cl(true,'Unterauftragnehmer',fs4);
      cl(true,'Unterauftragnehmer',fs4);
      cl(true,'Unterauftragnehmer',fs4);
      cl(false,'Unterauftragnehmer',fs4);
    end;
begin
  fn:=InputBox('Datenexport Analysearten','Dateiname für Analysearten:','ANALYSE'); //##
  if Length(fn)=0 then exit;


  try
    fs:=TFilestream.Create(fn+'.TXT',fmCreate or fmShareExclusive);
  except
    fs:=nil;
  end;
  if fs=nil
    then begin ZurInfo('Datei '+fn+' kann nicht beschrieben werden.'); exit; end;
  fs1:=TFilestream.Create(fn+'1.TXT',fmCreate or fmShareExclusive);
  fs2:=TFilestream.Create(fn+'2.TXT',fmCreate or fmShareExclusive);
  fs3:=TFilestream.Create(fn+'3.TXT',fmCreate or fmShareExclusive);
  fs4:=TFilestream.Create(fn+'4.TXT',fmCreate or fmShareExclusive);
  fs1.Size:=0;
  fs2.Size:=0;
  fs3.Size:=0;
  fs4.Size:=0;
  fs.Size:=0;
  Kopfzeile;
  z:=0;
  AnalyseVz.FirstInt(nr,sn,found);
  while found do
    begin
      z:=z+1;
      LoadAnalyseart(sn,Data);
      if Data.ErgebnisDarstellung>0
        then LoadErgebnis(Data.ErgebnisDarstellung,Erg)
        else Clear(Erg,Sizeof(Erg));
      clm(Stri(Data.Nummer));
      clm(Stri(Data.AnzahlWerte));
      clm(Strip(Data.Kurztext));
      clm(Strip(Data.Oberbegriff));
      clm(Strip(Data.LangtextD));
      clm(Strip(Data.LangtextE));
      clm(Rdms(Data.Vkpreis[1]));
      clm(Rdms(Data.Vkpreis[2]));
      clm(Rdms(Data.Vkpreis[3]));
      clm(Stri(Data.WerteDarstellung));
      clm(Stri(Data.ErgebnisDarstellung));
      clm(Stri(Data.Deaktiviert));
      clm(Stri(Data.ProbenscheinMitSollwert));
      clm(ZeitStri(Data.UntersuchungsDauer));
      clm(Stri(Data.Akkreditiert));
      clm(Stri(Data.ProbenMenge));
      clm(Stri(Data.WerteDatei));
      clm(Stri(Data.AdditionalInfo));
      clm(Stri(Data.LaborGruppe));
      clm(DatumStri(Data.GueltigAb));
      clm(Strip(Data.PreislisteSel));
      clm(Stri(Data.MaxRabatt));
      clm(Stri(Data.Kostenstellen5[1].Kostenstelle));
      clm(Stri(Data.Kostenstellen5[1].Anteil));
      clm(Stri(Data.Kostenstellen5[2].Kostenstelle));
      clm(Stri(Data.Kostenstellen5[2].Anteil));
      clm(Stri(Data.Kostenstellen5[3].Kostenstelle));
      clm(Stri(Data.Kostenstellen5[3].Anteil));
      clm(Stri(Data.Kostenstellen5[4].Kostenstelle));
      clm(Stri(Data.Kostenstellen5[4].Anteil));
      clm(Stri(Data.Kostenstellen5[5].Kostenstelle));
      clm(Stri(Data.Kostenstellen5[5].Anteil));
      clm(Strip(Erg.Kuerzel));
      Stl:=TStringlist.Create;
      GetStlFromBuffer(Erg.TextDE,Sizeof(Erg.TextDE),Stl);
      for i:=1 to 8 do
        if i<=Stl.Count
          then clm(Strip(Stl[i-1]))
          else clm('');
//MD 14.12.2011 Beginn
      if Data.Unterauftrag > 0
        then
          begin
            clm('1');
            clm(stri(Data.StdUAuftrNehmer));
          end
        else
          begin
            clm('0');
            clm('');
          end;
//MD 14.12.2011 Ende

      clm(DecodeStruktur(Data.StrukturKey[1], True));  //MD 14.10.2011
      clm(DecodeStruktur(Data.StrukturKey[2], True));  //MD 14.10.2011
      clm(DecodeStruktur(Data.StrukturKey[3], True));  //MD 14.10.2011
      clm(DecodeStruktur(Data.StrukturKey[4], True));  //MD 14.10.2011
      clm(DecodeStruktur(Data.StrukturKey[5], True));  //MD 14.10.2011
      cle('');

      for i:=1 to MaxPruefItems do
       if (Length(Strip(Data.Teil[i].BezeichnungD))>0) or
          (Length(Strip(Data.Teil[i].BezeichnungE))>0)
       then
        begin
          cl(true,Stri(Data.Nummer),fs1);
          cl(true,Strip(Data.Teil[i].BezeichnungD),fs1);
          cl(true,Strip(Data.Teil[i].BezeichnungE),fs1);
          cl(true,Strr(Data.Teil[i].MinWertGruenV),fs1);
          cl(true,Strr(Data.Teil[i].MaxWertGruenV),fs1);
          cl(true,Strr(Data.Teil[i].MinWertGelbV),fs1);
          cl(true,Strr(Data.Teil[i].MaxWertGelbV),fs1);
          cl(true,Strr(Data.Teil[i].MaxWertNnV),fs1);
          cl(true,Strr(Data.Teil[i].MaxWertNbV),fs1);
          cl(true,Strip(Data.Teil[i].EinheitV),fs1);
          cl(true,Stri(Data.Teil[i].dpV),fs1);
          cl(true,Stri(Data.Teil[i].MethodeNr),fs1);
          cl(true,Stri(Data.Teil[i].FixListeNr),fs1);
          cl(true,Stri(Data.Teil[i].VarListeNr),fs1);
          cl(true,Stri(Data.Teil[i].WerListeNr),fs1);
          cl(false,Strip(Data.Teil[i].Formel),fs1);
        end;

      Stl:=TStringlist.Create;
      GetStlFromBuffer(Data.Einwaage,Sizeof(Data.Einwaage),Stl);
      if Stl.Count>0
        then
          begin
            cl(true,Stri(Data.Nummer),fs2);
            cl(false,Stl.Text,fs2);
          end;
      Stl.Free;

      Stl:=TStringlist.Create;
      GetStlFromBuffer(Data.Notizen,Sizeof(Data.Notizen),Stl);
      if Stl.Count>0
        then
          begin
            cl(true,Stri(Data.Nummer),fs3);
            cl(false,Stl.Text,fs3);
          end;
      Stl.Free;

      Stl:=TStringlist.Create;
      GetStlFromBuffer(Data.Unterauftragnehmer,Sizeof(Data.Unterauftragnehmer),Stl);
      if Stl.Count>0
        then
          begin
            cl(true,Stri(Data.Nummer),fs4);
            while Stl.Count<4 do Stl.Add('');
            for i:=0 to Stl.Count-2 do
              cl(true,Stl[i],fs4);
            cl(false,Stl[Stl.Count-1],fs4);  // letzten String mit Abschluss
          end;
      Stl.Free;

      AnalyseVz.NextInt(nr,sn,found);
    end;
  fs.Free;
  fs1.Free;
  fs2.Free;
  fs3.Free;
  fs4.Free;
  ZurInfo(sx1('Fertig. %1 Analysearten wurden geschrieben.',Stri(z)));
end;                                                                {##}

procedure TMain.DatenexportKundendaten1Click(Sender: TObject);      {##}
var i,nr,sn,z : integer;
    found : boolean;
    fn,st : string;
    //w: word;
    fs,fs1,fs2,fs3,fs4,fs5,fs6,fs7,fs8, fs9 : TFileStream;                      //MD 07.02.2012
    Data : KundenType;
    Stl : TStringlist;
    procedure cl(more:boolean; st:ansistring; var fs:TFilestream);
    var i : integer;
    begin
      repeat
        i:=Pos('"',st);
        if i>0 then st[i]:=#39;
      until i=0;
      repeat
        i:=Pos(#13,st);
        if i>0 then st[i]:=',';
      until i=0;
      repeat
        i:=Pos(#10,st);
        if i>0 then Delete(st,i,1);
      until i=0;
      st:='"'+st+'"';
      if more then st:=st+';' else st:=st+#13#10;                               //MD 07.02.2012
      fs.Write(st[1],Length(st));
    end;
    procedure clm(st:ansistring); begin cl(true,st,fs); end;
    procedure cle(st:ansistring); begin cl(false,st,fs); end;
    procedure Kopfzeile;
    begin
      clm('Nummer');
      clm('Kategorie');
      clm('Kürzel');
      clm('Firma');
      clm('Zusatz1');
      clm('Zusatz2');
      clm('Strasse');
      clm('LandKz');
      clm('Plz');
      clm('Ort');
      clm('Land');
      clm('Postfach');
      clm('PostfachPlz');
      clm('Telefon');
      clm('Telefax');
      clm('eMail');
      clm('Lieferadresse-Firma');
      clm('Lieferadresse-Zusatz');
      clm('Lieferadresse-Strasse');
      clm('Lieferadresse-LandKz');
      clm('Lieferadresse-Plz');
      clm('Lieferadresse-Ort');
      clm('Lieferadresse-Land');
      clm('Rechnungadresse-Firma');
      clm('Rechnungadresse-Zusatz');
      clm('Rechnungadresse-Strasse');
      clm('Rechnungadresse-LandKz');
      clm('Rechnungadresse-Plz');
      clm('Rechnungadresse-Ort');
      clm('Rechnungadresse-Land');
      clm('Berichtadresse-Firma');
      clm('Berichtadresse-Zusatz');
      clm('Berichtadresse-Strasse');
      clm('Berichtadresse-LandKz');
      clm('Berichtadresse-Plz');
      clm('Berichtadresse-Ort');
      clm('Berichtadresse-Land');
      clm('Konto');
      clm('BLZ');
      clm('Bankname');
      clm('Formular');
      clm('Katalog');
      clm('Brief');
      clm('Valoo');
      clm('Version');
      clm('PharmaFlag');
      clm('Mailing1');
      clm('Mailing2');
      clm('MailDat1');
      clm('MailDat2');
      clm('Aktion');
      clm('Sonderkz1');
      clm('Sonderkz2');
      clm('Sprache');
      clm('Internet');
      clm('PreisKategorie');
      clm('Sperrflag');
      clm('Mwstkz');
      clm('RabattProzent');
      clm('SkontoTage');
      clm('SkontoProzent');
      clm('NettoTage');
      clm('BinKuLiNr');
      clm('Deaktiviert');
      clm('PollenInfoDatum');
      clm('PBstempeln');
      clm('PbPdfStattPi');
      clm('UmstId');
      cle('Aenderungsdat');                                                     //MD 07.02.2012

      cl(true,'Nummer',fs1);
      cl(true,'Ansp-Pos',fs1);                                                  //MD 07.02.2012
      cl(true,'Anrede',fs1);
      cl(true,'Titel',fs1);
      cl(true,'Vorname',fs1);
      cl(true,'Name Ansprechpartner',fs1);
      cl(true,'Telefon',fs1);
      cl(true,'Telefax',fs1);
      cl(true,'Handy',fs1);
      cl(true,'eMail',fs1);
      cl(true,'Briefanrede',fs1);
      cl(true,'Notiz',fs1);
      cl(false,'--',fs1);

      cl(true,'Nummer',fs2);
      cl(false,'Sonstiges',fs2);

      cl(true,'Nummer',fs3);
      cl(false,'Notizen',fs3);

      cl(true,'Nummer',fs4);
      cl(false,'Faktunotizen',fs4);

      cl(true,'Nummer',fs5);
      cl(false,'Prüfberichtnotizen',fs5);

      cl(true,'Nummer',fs6);
      cl(false,'Probeneingangnotizen',fs6);

      cl(true,'Nummer',fs7);
      cl(false,'BerichtPdfEmail',fs7);

      cl(true,'Nummer',fs8);                                                    //MD 07.02.2012
      cl(false,'FaktuNotizen2',fs8);                                            //MD 07.02.2012

      cl(true,'Nummer',fs9);                                                    //MD 07.02.2012
      cl(false,'PaNotizen',fs9);                                                //MD 07.02.2012

   end;
begin
  fn:=InputBox('Datenexport Kundendaten','Dateiname für Kunden:','KUNDEN');
  if Length(fn)=0 then exit;


  try
    fs:=TFilestream.Create(fn+'.TXT',fmCreate or fmShareExclusive);
  except
    fs:=nil;
  end;
  if fs=nil
    then begin ZurInfo('Datei '+fn+' kann nicht beschrieben werden.'); exit; end;
  fs1:=TFilestream.Create(fn+'1.TXT',fmCreate or fmShareExclusive);
  fs2:=TFilestream.Create(fn+'2.TXT',fmCreate or fmShareExclusive);
  fs3:=TFilestream.Create(fn+'3.TXT',fmCreate or fmShareExclusive);
  fs4:=TFilestream.Create(fn+'4.TXT',fmCreate or fmShareExclusive);
  fs5:=TFilestream.Create(fn+'5.TXT',fmCreate or fmShareExclusive);
  fs6:=TFilestream.Create(fn+'6.TXT',fmCreate or fmShareExclusive);
  fs7:=TFilestream.Create(fn+'7.TXT',fmCreate or fmShareExclusive);
  fs8:=TFilestream.Create(fn+'8.TXT',fmCreate or fmShareExclusive);             //MD 07.02.2012
  fs9:=TFilestream.Create(fn+'9.TXT',fmCreate or fmShareExclusive);             //MD 07.02.2012
  fs1.Size:=0;
  fs2.Size:=0;
  fs3.Size:=0;
  fs4.Size:=0;
  fs5.Size:=0;
  fs6.Size:=0;
  fs7.Size:=0;
  fs8.Size:=0;                                                                  //MD 07.02.2012
  fs9.Size:=0;                                                                  //MD 07.02.2012
  fs.Size:=0;
  Kopfzeile;
  z:=0;
  KundenNrVz.FirstInt(nr,sn,found);
  while found do
    begin
      z:=z+1;
      LoadKunde(sn,Data);
      clm(Stri(Data.Nummer));
      clm(Stri(Data.Kategorie_));
      clm(Strip(Data.KKuerzel));
      clm(Strip(Data.Firma));
      clm(Strip(Data.Zusatz1));
      clm(Strip(Data.Zusatz2));
      clm(Strip(Data.KStrasse));
      clm(Strip(Data.LandKz));
      clm(Strip(Data.Plz));
      clm(Strip(Data.Ort));
      clm(Strip(LandausLandKz(Data.Landkz, True)));
      clm(Strip(Data.Postfach));
      clm(Strip(Data.PostfachPlz));
      clm(Strip(Data.Telefon));
      clm(Strip(Data.Telefax));
      clm(Strip(Data.eMail));
      clm(Strip(Data.Lieferadresse.Firma));
      clm(Strip(Data.Lieferadresse.Zusatz));
      clm(Strip(Data.Lieferadresse.Strasse));
      clm(Strip(Data.Lieferadresse.LandKz));
      clm(Strip(Data.Lieferadresse.Plz));
      clm(Strip(Data.Lieferadresse.Ort));
      clm(Strip(Data.LiLand));
      clm(Strip(Data.Rechnungadresse.Firma));
      clm(Strip(Data.Rechnungadresse.Zusatz));
      clm(Strip(Data.Rechnungadresse.Strasse));
      clm(Strip(Data.Rechnungadresse.LandKz));
      clm(Strip(Data.Rechnungadresse.Plz));
      clm(Strip(Data.Rechnungadresse.Ort));
      clm(Strip(Data.RgLand));
      clm(Strip(Data.Berichtadresse.Firma));
      clm(Strip(Data.Berichtadresse.Zusatz));
      clm(Strip(Data.Berichtadresse.Strasse));
      clm(Strip(Data.Berichtadresse.LandKz));
      clm(Strip(Data.Berichtadresse.Plz));
      clm(Strip(Data.Berichtadresse.Ort));
      clm(Strip(Data.BeLand));
      clm(Strip(Data.Konto));
      clm(Strip(Data.BLZ));
      clm(Strip(Data.Bankname));
      clm(Strr(Data.Formular));
      clm(Strr(Data.Katalog));
      clm(Strr(Data.Brief));
      clm(Strr(Data.Valoo));
      clm(Strip(Data.Version));
      clm(Strr(Data.PharmaFlag));
      clm(Strr(Data.Mailing1));
      clm(Strr(Data.Mailing2));
      clm(DatumStri(Data.MailDat1));
      clm(DatumStri(Data.MailDat2));
      clm(Strr(Data.Aktion));
      clm(Strr(Data.Sonderkz1));
      clm(Strr(Data.Sonderkz2));
      clm(Strr(Data.Sprache));
      clm(Strip(Data.Internet));
      clm(Strr(Data.PreisKategorie));
      clm(Strr(Data.Sperrflag));
      clm(Strr(Data.Mwstkz));
      clm(Strr(Data.RabattProzent_Neu));
      clm(Strr(Data.SkontoTage));
      clm(Strr(Data.SkontoProzent));
      clm(Strr(Data.NettoTage));
      clm(Strip(Data.BinKuLiNr));
      clm(Strr(Data.Deaktiviert));
      clm(DatumStri(Data.PollenInfoDatum));
      clm(Strr(Data.PBstempeln));
      clm(Strr(Data.PbPdfStattPi));
      st:=Strip(Data.UmstIdAltern);
      if Length(st)=0 then st:=Strip(Data.UmstId);
      clm(NoBlank(st));
      cle(DateToStr(Data.Aenderungsdat));                                       //MD 07.02.2012

      for i:=1 to 10 do
       if Length(Strip(Data.Ansprechpartner[i].Name))>0
       then
        begin
          cl(true,Stri(Data.Nummer),fs1);
          cl(true,Stri(i),fs1);                                                 //MD 07.02.2012
          cl(true,Strip(Data.Ansprechpartner[i].Anrede),fs1);
          cl(true,Strip(Data.Ansprechpartner[i].Titel),fs1);
          cl(true,Strip(Data.Ansprechpartner[i].Vorname),fs1);
          cl(true,Strip(Data.Ansprechpartner[i].Name),fs1);
          cl(true,Strip(Data.Ansprechpartner[i].Telefon),fs1);
          cl(true,Strip(Data.Ansprechpartner[i].Telefax),fs1);
          cl(true,Strip(Data.Ansprechpartner[i].Handy),fs1);
          cl(true,Strip(Data.Ansprechpartner[i].eMail),fs1);
          cl(true,Strip(Data.Ansprechpartner[i].Briefanrede),fs1);
          Stl:=TStringlist.Create;
          GetStlFromBuffer(Data.Ansprechpartner[i].Notiz,Sizeof(Data.Ansprechpartner[i].Notiz),Stl);
          cl(true,Stl.Text,fs1);
          Stl.Free;
          cl(false,'',fs1);
        end;

      Stl:=TStringlist.Create;
      GetStlFromBuffer(Data.Sonstiges,Sizeof(Data.Sonstiges),Stl);
      if Stl.Count>0
        then
          begin
            cl(true,Stri(Data.Nummer),fs2);
            cl(false,Stl.Text,fs2);
          end;
      Stl.Free;

      Stl:=TStringlist.Create;
      GetStlFromBuffer(Data.Notizen,Sizeof(Data.Notizen),Stl);
      if Stl.Count>0
        then
          begin
            cl(true,Stri(Data.Nummer),fs3);
            cl(false,Stl.Text,fs3);
          end;
      Stl.Free;

      Stl:=TStringlist.Create;
      GetStlFromBuffer(Data.FaktuNotizen,Sizeof(Data.FaktuNotizen),Stl);
      if Stl.Count>0
        then
          begin
            cl(true,Stri(Data.Nummer),fs4);
            cl(false,Stl.Text,fs4);
          end;
      Stl.Free;

      Stl:=TStringlist.Create;
      GetStlFromBuffer(Data.PruefberichtNotizen,Sizeof(Data.PruefberichtNotizen),Stl);
      if Stl.Count>0
        then
          begin
            cl(true,Stri(Data.Nummer),fs5);
            cl(false,Stl.Text,fs5);
          end;
      Stl.Free;

      Stl:=TStringlist.Create;
      GetStlFromBuffer(Data.ProbeneingangNotizen,Sizeof(Data.ProbeneingangNotizen),Stl);
      if Stl.Count>0
        then
          begin
            cl(true,Stri(Data.Nummer),fs6);
            cl(false,Stl.Text,fs6);
          end;
      Stl.Free;

      Stl:=TStringlist.Create;
      GetStlFromBuffer(Data.BerichtPdfEmail,Sizeof(Data.BerichtPdfEmail),Stl);
      st:='';
      if stl.Count > 0
        then
           begin
              cl(true,Stri(Data.Nummer),fs7);
              for i:=0 to Stl.Count-1 do
                begin
                  if i = Stl.Count-1 then St:= st + Stl[i]
                                     else St:= st + Stl[i] + '; ';
                end;
              cl(False,St,fs7);
           end;
      st:='';
      Stl.Free;

//MD 07.02.2012 beginn
      Stl:=TStringlist.Create;
      GetStlFromBuffer(Data.FaktuNotizen2,Sizeof(Data.FaktuNotizen2),Stl);
      if Stl.Count>0
        then
          begin
            cl(true,Stri(Data.Nummer),fs8);
            cl(false,Stl.Text,fs8);
          end;
      Stl.Free;

      Stl:=TStringlist.Create;
      GetStlFromBuffer(Data.ProbeneingangNotizen,Sizeof(Data.PaNotizen),Stl);
      if Stl.Count>0
        then
          begin
            cl(true,Stri(Data.Nummer),fs9);
            cl(false,Stl.Text,fs9);
          end;
      Stl.Free;
//MD 07.02.2012 Ende

      KundenNrVz.NextInt(nr,sn,found);
    end;
  fs.Free;
  fs1.Free;
  fs2.Free;
  fs3.Free;
  fs4.Free;
  fs5.Free;
  fs6.Free;
  fs7.Free;
  fs8.Free;                                                                     //MD 07.02.2012
  fs9.Free;                                                                     //MD 07.02.2012
  ZurInfo('Fertig. '+Stri(z)+' Kundensätze wurden geschrieben.');
end;                                                                {##}

procedure TMain.MeldunganVeterinrdienst1Click(Sender: TObject);
var Prg : TAuswertFrage;
begin
  if CheckZugriffT(120)=false then exit;
  Application.CreateForm(TAuswertFrage,Prg);
  Prg.Init(8);   // 28.09.2009
end;

procedure TMain.Memorycheckonshutdown1Click(Sender: TObject);
begin
  Memorycheckonshutdown1.Checked := not Memorycheckonshutdown1.Checked;
  ReportMemoryLeaksOnShutDown := Memorycheckonshutdown1.Checked;
end;

procedure TMain.DatenexportErgebnisse1Click(Sender: TObject);       {##}
var i,nr,z : integer;
    fn : string;
    fs : TFileStream;
    Data : ErgebnisType;
    Stl : TStringlist;
    procedure cl(more:boolean; st:ansistring; var fs:TFilestream);
    var i : integer;
    begin
      repeat
        i:=Pos('"',st);
        if i>0 then st[i]:=#39;
      until i=0;
      repeat
        i:=Pos(#13,st);
        if i>0 then st[i]:=',';
      until i=0;
      repeat
        i:=Pos(#10,st);
        if i>0 then Delete(st,i,1);
      until i=0;
      st:='"'+st+'"';
      if more then st:=st+',' else st:=st+#13#10;
      fs.Write(st[1],Length(st));
    end;
    procedure clm(st:ansistring); begin cl(true,st,fs); end;
    procedure cle(st:ansistring); begin cl(false,st,fs); end;
    procedure Kopfzeile;
    begin
      clm('Nummer');
      clm('Kürzel');
      clm('Alternative');
      clm('HaupttextD');
      clm('Ergebnis-gruenD');
      clm('Ergebnis-gelbD');
      clm('Ergebnis-rotD');
      clm('HaupttextE');
      clm('Ergebnis-gruenE');
      clm('Ergebnis-gelbE');
      clm('Ergebnis-rotE');
      cle('frei');
    end;
begin
  fn:=InputBox('Datenexport Ergebnisse','Dateiname für Ergebnisse:','ERGEBNIS');
  if Length(fn)=0 then exit;

  try
    fs:=TFilestream.Create(fn+'.TXT',fmCreate or fmShareExclusive);
  except
    fs:=nil;
  end;
  if fs=nil
    then begin ZurInfo('Datei '+fn+' kann nicht beschrieben werden.'); exit; end;
  fs.Size:=0;
  Kopfzeile;
  z:=0;
  for nr:=1 to fFilesize(fErgebnis)-1 do
    begin
      fSeek(fErgebnis,nr);
      fRead(fErgebnis,Data);
      if Length(Strip(Data.Kuerzel))>0
        then
          begin
            z:=z+1;
            clm(Stri(Data.Nummer));
            clm(Strip(Data.Kuerzel));
            clm(Stri(Data.Alternativen[1]));
            Stl:=TStringlist.Create;
            GetStlFromBuffer(Data.TextDE,Sizeof(Data.TextDE),Stl);
            while Stl.Count<8 do Stl.Add('');
            for i:=0 to 7 do clm(Stl[i]);
            Stl.Free;
            cle('');
          end;
    end;
  fs.Free;
  ZurInfo('Fertig. '+Stri(z)+' Ergebnis-Datesätze wurden geschrieben.');
end;                                                                {##}

procedure TMain.DatenexportZusatztexte1Click(Sender: TObject);      {##}
var nr,z : integer;
    fn : string;
    fs : TFileStream;
    Data : ErgTextType;
    Stl : TStringlist;
    procedure cl(more:boolean; st:ansistring; var fs:TFilestream);
    var i : integer;
    begin
      repeat
        i:=Pos('"',st);
        if i>0 then st[i]:=#39;
      until i=0;
      repeat
        i:=Pos(#13,st);
        if i>0 then st[i]:=',';
      until i=0;
      repeat
        i:=Pos(#10,st);
        if i>0 then Delete(st,i,1);
      until i=0;
      st:='"'+st+'"';
      if more then st:=st+',' else st:=st+#13#10;
      fs.Write(st[1],Length(st));
    end;
    procedure clm(st:ansistring); begin cl(true,st,fs); end;
    procedure cle(st:ansistring); begin cl(false,st,fs); end;
    procedure Kopfzeile;
    begin
      clm('Nummer');
      clm('Kürzel');
      cle('Text');
    end;
begin
  fn:=InputBox('Datenexport Zusatz-Ergebnistexte','Dateiname für Zusatz-Ergebnistexte:','ERGTEXT');
  if Length(fn)=0 then exit;

  try
    fs:=TFilestream.Create(fn+'.TXT',fmCreate or fmShareExclusive);
  except
    fs:=nil;
  end;
  if fs=nil
    then begin ZurInfo('Datei '+fn+' kann nicht beschrieben werden.'); exit; end;
  fs.Size:=0;
  Kopfzeile;
  z:=0;
  for nr:=1 to fFilesize(fErgebnisText)-1 do
    begin
      fSeek(fErgebnisText,nr);
      fRead(fErgebnisText,Data);
      if Length(Strip(Data.Kuerzel))>0
        then
          begin
            z:=z+1;
            clm(Stri(Data.Nummer));
            clm(Strip(Data.Kuerzel));
            Stl:=TStringlist.Create;
            GetStlFromBuffer(Data.Textblock,Sizeof(Data.Textblock),Stl);
            cle(Stl.Text);
            Stl.Free;
          end;
    end;
  fs.Free;
  ZurInfo('Fertig. '+Stri(z)+' Zusatz-Ergebnis-Texte wurden geschrieben.');
end;                                                                {##}

procedure TMain.DefinitionvonPaketen1Click(Sender: TObject);
var Prg : TPaketAuswahl;
begin
  //if CheckZugriffT(98)=false then exit;
  Application.CreateForm(TPaketAuswahl,Prg);
  Prg.Run;
end;

procedure TMain.AnwesenheitPruefleiter1Click(Sender: TObject);
var i,k,nr,zn : integer;
    b,found : boolean;
    st : string;
    SelEingabe : TSelEingabe;
    Stl : TStringlist;
    hZugriff : ZugriffType;
begin
  if CheckZugriffT(9)=false then exit;
  Application.CreateForm(TSelEingabe,SelEingabe);
  SelEingabe.InfoLabel.Caption:=gx('359:Anwesenheiten der Prüfleiter');
  Stl:=TStringlist.Create;
  Fix.Load;
  ZugriffNrVz.FirstInt(zn,k,found);
  while found do
    begin
      fSeek(fZugriff,k);
      fRead(fZugriff,hZugriff);
      if (hZugriff.Nummer>0) and (hZugriff.Laborleiter=1)
        then
          begin
            st:=Stri(hZugriff.Nummer)+' '+Strip(hZugriff.Nachname)+','+Strip(hZugriff.Vorname);
            if Length(Strip(hZugriff.Funktion))>0
               then st:=st+' * '+Strip(hZugriff.Funktion);
            b:=false;
            for i:=1 to 30 do if Fix.FixData.PruefleiterAnwesenheit_[i]=hZugriff.Nummer then b:=true;
            SelEingabe.Add(b,st);
          end;
      ZugriffNrVz.NextInt(zn,k,found);
    end;
  SelEingabe.ShowModal;
  if SelEingabe.Ergebnis=1
    then
      begin
        Fix.Load;
        Clear(Fix.FixData.PruefleiterAnwesenheit_,Sizeof(Fix.FixData.PruefleiterAnwesenheit_));
        k:=0;
        for i:=0 to SelEingabe.CheckBox.Items.Count-1 do
          begin
            if SelEingabe.CheckBox.Checked[i]
              then
                begin
                  nr:=ValNr(SelEingabe.CheckBox.Items[i]);
                  k:=k+1;
                  if k<=30 then Fix.FixData.PruefleiterAnwesenheit_[k]:=nr;
                end;
          end;
        Fix.Save;
      end;
  Stl.Free;
  SelEingabe.Free;
end;

procedure TMain.AnzahlAktiverAnalysenClick(Sender: TObject);
var Prg : TDruckFrage;
    VonJahr,BisJahr,DruckArt,NurKunr,Anr : integer;
    SofortDruck : boolean;
    VonPi,BisPi : TTag;
    xfn,st,Keyst : astring;
    fsExcel : TFileStream;
    Drucker : TDru;
    Kopf : record
               Jahr     : word;
               Sonstwas : word;
               Infos    : integer;
           end;
    AnzArr : array [0..4000] of word;

    procedure Auswertung;
    var i,sn,kn,z,ze,zz,ArchivJahr,mk,kk : integer;
        MerkPos,MerkPos2 : int64;
        fn : astring;
        found,b : boolean;
        fs : TFileStream;
        ProbenSatz : ProbenType;
        PrSatz : PruefType;
        hAnSatz : AnalyseType;
        Info : TInfoTextanzeige;
        procedure EineZeile(sn:integer);
        begin
          if sn>4000 then exit;
          with Drucker do
            begin
              if (PrintNr<=1) or (PrintNr>70)
                then
                  begin
                    if PrintNr>1 then PrintNewpage;
                    StartPage(2,0,0);
                    PrintStand(gx('360:Anzahl von Analysen'));
                    if NurKunr>0 then PrintXY(1,5,gx('361:Nur Kunde-Nr. ')+Stri(NurKunr));
                    PrintXY(1,6,gx('362:Zeitraum ')+DatumStri(VonPi)+' - '+DatumStri(BisPi));
                    SetSchrift(38,0,0,'');
                    PrintXY(1,8,gx('363:Nummer'));
                    PrintXY(9,8,gx('364:Bezeichnung der Analyse'));
                    PrintXYR(80,8,gx('365:Anzahl'));
                    RahmenXY(1,8,80,8,1,0,0);
                    PrintNr:=10;
                  end;
              LoadAnalyseart(sn,hAnSatz);
              PrintXY( 1,-1,Stri(hAnSatz.Nummer));
              PrintXY(9,-1,Strip(hAnSatz.Oberbegriff));
              PrintXYR(80,-1,Stri(AnzArr[sn]));
              PrintNewline;
              z:=z+1;
            end;
        end;
        procedure EineExcelZeile(sn:integer);
        var st : astring;
        begin
          if sn>4000 then exit;
          LoadAnalyseart(sn,hAnSatz);
          st:=Stri(hAnSatz.Nummer)+';'+Strip(hAnSatz.Oberbegriff)+';'+
              Stri(AnzArr[sn])+';'+
              #13#10;
          fsExcel.Write(st[1],Length(st));
          ze:=ze+1;
        end;
    begin
      Application.CreateForm(TInfoTextanzeige,Info);
      Info.SetMax(100,gx('366:Das Archiv wird durchsucht...'));
      VonJahr:=Vali(Copy(DatumStri(VonPi),7,4));
      BisJahr:=Vali(Copy(DatumStri(BisPi),7,4));
      if VonJahr<2000 then VonJahr:=2000;
      if BisJahr>2050 then BisJahr:=2050;
      z:=0; ze:=0;
      Clear(AnzArr,Sizeof(AnzArr));

      for ArchivJahr:=VonJahr to BisJahr do
        begin
          fn:=NormDirVz+'ARCHIV'+Rights(Stri(ArchivJahr),2)+'.DES'; //##
          fs:=nil;
          if FileExists(fn)
            then
              begin
                zz:=0;
                repeat
                  try
                    fs:=TFileStream.Create(fn,fmOpenRead or fmShareDenyNone);
                    zz:=-1;
                  except
                    zz:=zz+1;
                    if zz>50
                      then zz:=-2;  // fehlerhaft abbrechen
                    Sleep(100);
                  end;
                until zz<0;
                if zz=-1
                  then
                    begin
                      Info.SetMax(10,sx1(gx('367:Das Archiv %1 wird durchsucht'),Stri(ArchivJahr)));
                      MerkPos:=0;
                      fs.Position:=0;
                      fs.Read(Kopf,Sizeof(Kopf));
                      fs.Position:=Sizeof(Kopf);
                      if fs.Position<fs.Size-4
                        then                   // nur weitermachen, wenn Datei groß genug ist
                          repeat
                            mk:=fs.Position;
                            if mk>MerkPos
                              then
                                begin
                                  Info.Up;
                                  MerkPos:=MerkPos+fs.Size div 10;
                                end;
                            fs.Read(zz,4);  // Länge des Datenblocks
                            if zz=0
                              then break;
                            fs.Read(ProbenSatz,Sizeof(ProbenSatz));
                            MerkPos2:=fs.Position;
                            kk:=-1;
                            if NurKunr=0
                              then b:=true
                              else
                                begin
                                  b:=false;
                                  if NurKuNr=ProbenSatz.KundenNummer0 then kk:=0;
                                  if NurKuNr=ProbenSatz.KundenNummer1 then kk:=1;
                                  if NurKuNr=ProbenSatz.KundenNummer2 then kk:=2;
                                  if kk>=0 then b:=true;
                                end;
                            if b
                            then
                            begin
                             fs.Position:=MerkPos2;  // Pruefergebnisse+Analysen lesen
                             for i:=1 to MaxPruefAuftrag do
                              if (ProbenSatz.PruefAuftrag[i].Art>0)
                                then
                                  begin
                                    fs.Read(PrSatz,Sizeof(PrSatz));
                                    fs.Read(hAnSatz,Sizeof(hAnSatz));
                                    if (NurKunr=0) or
                                       (ProbenSatz.PruefAuftrag[i].FuerKunde=kk)
                                     then
                                      if (ProbenSatz.PIDat>=VonPi) and (ProbenSatz.PiDat<=BisPi)
                                       then
                                        begin
                                          if PrSatz.Status in [1,2]  // druckbar oder fertig gedruckt
                                            then
                                              begin
                                                sn:=AnalyseVz.ReadInt(ProbenSatz.PruefAuftrag[i].Art);
                                                if (sn>0) and (sn<=4000)
                                                  then AnzArr[sn]:=AnzArr[sn]+1;
                                              end;
                                        end;
                                  end;
                            end;
                            fs.Position:=Min(fs.Size,mk+zz);  // alte Pos + Länge
                          until fs.Position>=fs.Size-4;
                      Info.Up;
                    end;
                if fs<>nil
                  then fs.Free;
              end;
        end;

      Info.SetMax(ProbPiVz.Anzahl div 32,gx('368:Die Liste wird vorbereitet...'));
      zz:=0;
      ProbPiVz.FirstStr(keyst,kn,found);
      while found do
        begin
          zz:=zz+1;
          if (zz and $1f)=$1f then Info.Up;
          LoadProbe(kn,ProbenSatz);
          if (ProbenSatz.PIDat>=VonPi) and (ProbenSatz.PiDat<=BisPi)
           then
            begin
              kk:=-1;
              if NurKunr=0
                              then b:=true
                              else
                                begin
                                  b:=false;
                                  if NurKuNr=ProbenSatz.KundenNummer0 then kk:=0;
                                  if NurKuNr=ProbenSatz.KundenNummer1 then kk:=1;
                                  if NurKuNr=ProbenSatz.KundenNummer2 then kk:=2;
                                  if kk>=0 then b:=true;
                                end;
              if b
               then
                for i:=1 to MaxPruefAuftrag do
                 if (ProbenSatz.PruefAuftrag[i].Art>0)
                 then
                 if (NurKunr=0) or
                    (ProbenSatz.PruefAuftrag[i].FuerKunde=kk)
                  then
                    begin
                      GetPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz);
                      if PrSatz.Status in [1,2]  // druckbar oder fertig gedruckt
                        then
                          begin
                            sn:=AnalyseVz.ReadInt(ProbenSatz.PruefAuftrag[i].Art);
                            if (sn>0) and (sn<=4000)
                              then AnzArr[sn]:=AnzArr[sn]+1;
                          end;
                    end;
            end;
          ProbPiVz.NextStr(Keyst,kn,found);
        end;
      Info.Free;
      if (DruckArt and 2)>0
        then
          begin
            AnalyseVz.FirstInt(ANr,sn,found);
            while found do
              begin
                if (sn>0) and (sn<=4000)
                 then
                  if AnzArr[sn]>0
                   then
                     begin
                       //LoadAnalyseart(sn,hAnSatz);
                       EineExcelZeile(sn);
                     end;
                AnalyseVz.NextInt(ANr,sn,found);
              end;
          end;
      if (DruckArt and 1)>0
        then
            begin
              AnalyseVz.FirstInt(ANr,sn,found);
              while found do
                begin
                  if (sn>0) and (sn<=4000)
                   then
                    if AnzArr[sn]>0
                     then
                      begin
                        EineZeile(sn);
                      end;
                  AnalyseVz.NextInt(ANr,sn,found);
                end;
              if Drucker.PrintNr>0 then Drucker.PrintNewpage;
            end
        else ZurInfo(sx2(gx('369:Es wurden %1 Einträge gefunden und in %2 geschrieben.'),Stri(ze),Ups(xfn)));
    end;
begin
  if CheckZugriffT(124)=false then exit;
  Application.CreateForm(TDruckFrage,Prg);
  Prg.Init(5);
  Prg.Label16.Caption:=gx('371:Kundennummer (0=alle))');
  if Prg.ShowModal<>mrOk
    then begin Prg.Free; exit; end;
  VonPi:=DatumVali(FormDatum(Prg.VonDat1.Text));
  BisPi:=DatumVali(FormDatum(Prg.BisDat1.Text));
  if BisPi=0 then BisPi:=DatumVali(Datum);
  SofortDruck:=Prg.CheckDrucker.Checked=false;
  NurKuNr:=ValNr(Prg.KuNr1.Text);
  xfn:=Strip(Prg.ExcelName1.Text);
  fsExcel:=nil;
  DruckArt:=0;
  if Prg.DruckBox2.Checked then DruckArt:=DruckArt or 1;
  if Prg.ExcelBox2.Checked then DruckArt:=DruckArt or 2;
  Prg.Free;
  if BisPi<VonPi then exit;
  if BisPi=0 then BisPi:=DatumVali('31.12.2050');
  if VonPi=0 then VonPi:=DatumVali('01.01.1980');
  Clear(AnzArr,Sizeof(AnzArr));

  if (DruckArt and 1)>0
    then
      begin
        Drucker:=TDru.Create();
        Drucker.Reset(0);
        Drucker.Titel:=gx('372:Auswertung');
      end;
  if (DruckArt and 2)>0
    then
      begin
        if xfn='' then xfn:='AUSWERT.XLS';    //##
        fsExcel:=TFileStream.Create(xfn,fmOpenWrite or fmCreate or fmShareExclusive);
        fsExcel.Size:=0;
        st:=gx('373:AnalyseNr;Bezeichnung der Analysenart;Anzahl;')+#13#10;
        fsExcel.Write(st[1],Length(st));
      end;
  Auswertung;
  if (DruckArt and 2)>0
    then fsExcel.Free;
  if (DruckArt and 1)>0
    then
      begin
        if Drucker.PrintPageNr>0
          then begin if SofortDruck then Drucker.Print else Drucker.Preview; end
          else Drucker.NoPrint;
        Drucker.Free;
      end;
end;


procedure TMain.DefinitionvonVitaminen1Click(Sender: TObject);
var Prg : TTextEingabe;
begin
  Application.CreateForm(TTextEingabe,Prg);
  Prg.Init(31);   // ermöglicht die Bearbeitung der Datei VITAMIN.TXT
end;


procedure TMain.NeueDefinitionanlegen1Click(Sender: TObject);
var i,nr,control : integer;
    st : string;
    fs : TFilestream;
    Satz : ParaFixType;
    Item : TMenuItem;
begin
  if CheckZugriffT(54)=false then exit;
  st:=InputBox(gx('374:Definition von festen Parameterlisten'),gx('375:Geben Sie einen Namen für die Liste an:'),'');
  st:=Strip(st);
  nr:=0;
  for i:=1 to 99 do
    if FileExists(NormDirVz+'DEFFP'+Stri(i)+'.DES')=false  //##
      then begin nr:=i; break; end;
  if nr=0
    then begin ZurInfo(gx('376:Es ist keine Nummer mehr frei.')); exit; end;
  fs:=TFilestream.Create(NormDirVz+'DEFFP'+Stri(i)+'.DES',fmCreate or fmShareDenyNone);  //##
  Clear(Satz,Sizeof(Satz));
  SetStr(st,Satz.TextD,Sizeof(Satz.TextD));
  fs.Size:=0;
  fs.Write(Satz,Sizeof(Satz));   // 1.Satz an Pos=0 ist die Kennung
  fs.Free;

  Item:=TMenuItem.Create(DefinitionvonfestenParameterlisten1);
  Item.Caption:=st;
  Item.Tag:=nr;
  Item.OnClick:=ParameterFixEingabeClick;
  DefinitionvonfestenParameterlisten1.Add(Item);
  WinClr(gx('377:Definition ')+Stri(nr)+'='+st);
  WinSet(sx1(gx('378:Die Definition %1 wurde angelegt.'),Stri(nr)+'='+st));
  WinSet(gx('379:Unter Verwaltungen kann dieser Punkt ab sofort bearbeitet werden.'));
  WinSet(gx('380:Möchten Sie diesen Punkt jetzt aufrufen ?'));
  WinShowIcon(1,3,control);
  if control=0 then ParameterFixEingabeClick(Item);
end;

//MD 12.03.2013 Beginn
procedure TMain.PANummernnachtragen1Click(Sender: TObject);
var LfdNr,PANr,snr, snrPruef  : integer;
    ArchivMJ : TMonatJahr;
    PINr: String;
    PrSatz : ProbenType;
    PfSatz : PruefType;

begin
  PANr:=0;
  ArchivMj:=GetMonatJahr(InputBox('PA-Nummer nachtragen','In welchem Archiv (0=lfd)?',''));
  if ArchivMj=0
    then
    else
      if ArchivExists(ArchivMj)=false
        then begin ZurInfo('Archiv '+GiveMonatStr(ArchivMj)+' ex. nicht.'); exit; end
        else OpenArchiv(ArchivMj);

  repeat
    PINr:=InputBox('PA-Nummer nachtragen','Welche PI-Nr (10stellig ohne "PI")?','');
    LfDNr:=vali(InputBox('PA-Nummer nachtragen','Welche lfd. Nummer?',''));
    if (length(PINr)>0) and (LfdNr > 0)
      then
        begin
          if ArchivMJ=0
            then
              begin
                snr:=ProbPiVz.ReadStr(PINr);
                LoadProbe(snr,PrSatz);
                snrPruef:= PruefVz.ReadStr(GetPruefKey(PrSatz.PIDat,PrSatz.PiLfd,LfdNr));
                GetPruefung(PrSatz.PIDat,PrSatz.PILfd,LfdNr,PfSatz);
              end
            else
              begin
                snr:=ArProbPiVz.ReadStr(PINr);
                LoadArProbe(snr,PrSatz);
                snrPruef:= ArPruefVz.ReadStr(GetPruefKey(PrSatz.PIDat,PrSatz.PiLfd,LfdNr));
                GetArPruefung(PrSatz.PIDat,PrSatz.PILfd,LfdNr,PfSatz);
              end;
              PANr:=Vali(Inputbox('PA-Nummer nachtragen','Welche PA- Nummer?',Stri(PrSatz.PruefAuftrag[LfDNr].PaNr)));
              if PaNr > 0
                then
                  begin
                    Prsatz.PruefAuftrag[LfdNr].PaNr:= PaNr;
                    Pfsatz.PaNr:= PaNr;
                    if ArchivMJ=0
                      then
                        begin
                          SaveProbe(snr,Prsatz);
                          SavePruef(snrPruef,PfSatz);
                        end
                    else
                      begin
                          SaveArProbe(snr,Prsatz);
                          SaveArPruef(snrPruef,PfSatz);
                      end;
                  end;
        end;
  until (length(PiNr)=0) or (LfdNr = 0) or (PaNr = 0);

  if ArchivMJ <> 0 then CloseArchiv;

end;
procedure TMain.PApruefenClick(Sender: TObject);
var mAktuellePaNr,i,j,h,mVonPaNr,mBisPaNr,sn,control : integer;
    b : boolean;
    mj : TMonatJahr;
    st : string;
    Stl : TStringlist;
    ms : TMemorystream;
    PiSatz : ProbenType;
    KuSatz : KundenType;
    FaktuSatz : FaktuType;
    mResult: TStringlist;
    //PruefArr : PPruefArrayType;
begin
  Stl:=TStringlist.Create;
  mResult:= TStringlist.Create;
  try
    st:= InputBox('PA-Nummern prüfen','Geben Sie die Nummer ein, ab der geprüft werden soll:','390000');

    if Lefts(st,cxPAl)=cxPA
    then Delete(st,1,cxPAl);

    mVonPaNr:=Vali(st);
    if mVonPaNr<=0
    then exit;

    st:= InputBox('PA-Nummern prüfen','Geben Sie die Nummer ein, bis zu der geprüft werden soll:','396000');

    if Lefts(st,cxPAl)=cxPA
    then Delete(st,1,cxPAl);

    mBisPaNr:=Vali(st);
    if mBisPaNr<=0
    then exit;


    for mAktuellePaNr := mVonPaNr to mBisPaNr
    do begin
      stl.Clear;

      j:=FaktuVz.ReadInt(mAktuellePaNr);
      if j=0
      then begin
        mResult.Add(Format('Die Nr. %d existiert nicht.',[mAktuellePaNr]));
        continue;
      end;

      fSeek(fFaktu,j);
      fRead(fFaktu,FaktuSatz);
      GetKunde(FaktuSatz.KuNr,KuSatz);
      mResult.Add(Format('Die Nr. %d gehört zum Kunden %d %s und wurde am %s erstellt',[mAktuellePaNr, FaktuSatz.KuNr, Strip(KuSatz.KKuerzel), DatumStri(FaktuSatz.PiDat)]));
      Cursor:=crHourglass;
      Application.ProcessMessages;
    //New(PruefArr);
    //Clear(PruefArr^,Sizeof(PruefArr^));
      ms:=TMemoryStream.Create;
      try
        st:=GetProbenKey(FaktuSatz.KuNr,FaktuSatz.PiDat,0);    // 8+6+4
        ProbenVz.GetTeilSatznrListe(st,8+6,ms);
        for h:=0 to (ms.Size div 4)-1 do
          begin
            ms.Position:=h*4;
            ms.Read(sn,4);
            LoadProbe(sn,PiSatz);
            b:=false;
            for i:=1 to MaxPruefAuftrag do
              if PiSatz.PruefAuftrag[i].PaNr=mAktuellePaNr then b:=true;
            if b
              then Stl.Add('000:'+Stri(sn));    // ist dabei, lfd. Daten
          end;
        mj:=GetMjAusDat(FaktuSatz.PiDat);
        OpenArchiv(mj);
        ArProbenVz.GetTeilSatznrListe(st,8+6,ms);
        for h:=0 to (ms.Size div 4)-1 do
          begin
            ms.Position:=h*4;
            ms.Read(sn,4);
            LoadArProbe(sn,PiSatz);
            b:=false;
            for i:=1 to MaxPruefAuftrag do
              if PiSatz.PruefAuftrag[i].PaNr=mAktuellePaNr then b:=true;
            if b
              then Stl.Add(Rights('000'+Stri(mj),3)+':'+Stri(sn));    // ist dabei, Archiv
          end;
      finally
        ms.Free;
        Cursor:=crDefault;
      end;

//      mResult.AddStrings(stl);
//      mResult.Add(Format('Nummer %d gefunden',[mAktuellePaNr]));
      mResult.Add(Format('Es wurden %d %s-Datensätze gefunden.',[Stl.Count,cxPI]));
      for i:=0 to Min(10,Stl.Count-1) do
        begin
          st:=Stl[i];
          mj:=Vali(Copy(st,1,3));
          sn:=Vali(Copy(st,5,6));
          if mj=0
            then LoadProbe(sn,PiSatz)
            else
              begin
                OpenArchiv(mj);
                LoadArProbe(sn,PiSatz);
              end;
          mResult.Add('  '+cxPI+GetPiKey(PiSatz.PiDat,PiSatz.PiLfd)+'  '+Strip(PiSatz.Produkt)+' '+Strip(PiSatz.Charge1));
        end;
        mResult.Add('');
//      WinSet(gx('2667:Sollen sie geöffnet werden ?'));
//      if Stl.Count=0
//        then begin ZurInfo(gx('2668:Es ist kein Datensatz zu finden.')); control:=1; end
//        else

//      if Stl.Count=1
//        then control:=0                 // nicht fragen, öffnen
//        else WinShowIcon(3,3,control);  // bei mehr als 1 abfragen
//
//      if control=0
//        then
//          for i:=0 to Min(20,Stl.Count-1) do
//            begin
//              st:=Stl[i];
//              mj:=Vali(Copy(st,1,3));
//              sn:=Vali(Copy(st,5,6));
//              if mj=0
//                then LoadProbe(sn,PiSatz)
//                else
//                  begin
//                    OpenArchiv(mj);
//                    LoadArProbe(sn,PiSatz);
//                  end;
//  //            SatzEingabe(PiSatz.Kundennummer0,PiSatz.PiDat,PiSatz.PiLfd,mj); // je nach Abschluss lfd oder Archiv
//            end;
    end;//for

    if (mResult.Count > 0)
    then mResult.SaveToFile('PA-Pruefen.txt');
  finally
    Stl.Free;
    mResult.Free;

    LadisMessage(['PA-prüfen beendet','Ergebnis ist in "PA-Pruefen.txt"']);
  end;
end;

//MD 12.03.2013 Ende



procedure TMain.ParameterFixEingabeClick(Sender: TObject);
var i : integer;
    Prg : TFixParameterAuswahl;
begin
  if CheckZugriffT(55)=false then exit;
  i:=(Sender as TMenuItem).Tag;
  Application.CreateForm(TFixParameterAuswahl,Prg);
  Prg.Run(i);
end;

procedure TMain.NeueDefinitionanlegen2Click(Sender: TObject);
var i,nr,control : integer;
    st : string;
    fs : TFilestream;
    Satz : ParaVarType;
    Item : TMenuItem;
    Stl: TStringList;                                                           //MD 26.02.2013
begin
  if CheckZugriffT(90)=false then exit;
  Stl:= TStringList.Create;                                                     //MD 26.02.2013
  Stl.Clear;                                                                    //MD 26.02.2013
  st:=InputBox(gx('381:Definition von variablen Parameterlisten'),gx('382:Geben Sie einen Namen für die Liste an:'),'');
  st:=Strip(st);
  stl.Add(st);                                                                  //MD 26.02.2013
  nr:=0;
  for i:=1 to 99 do
    if FileExists(NormDirVz+'DEFVP'+Stri(i)+'.DES')=false  //##
      then begin nr:=i; break; end;
  if nr=0
    then begin ZurInfo(gx('383:Es ist keine Nummer mehr frei.')); exit; end;
  fs:=TFilestream.Create(NormDirVz+'DEFVP'+Stri(i)+'.DES',fmCreate or fmShareDenyNone); //##
  Clear(Satz,Sizeof(Satz));
  SetStlToBuffer(Satz.TextD,Sizeof(Satz.TextD),Stl);                            //MD 26.02.2013
  //SetStr(st,Satz.TextD,Sizeof(Satz.TextD));
  fs.Size:=0;
  fs.Write(Satz,Sizeof(Satz));   // 1.Satz an Pos=0 ist die Kennung
  fs.Free;
  Stl.Free;                                                                     //MD 26.02.2013

  Item:=TMenuItem.Create(DefinitionvonvariablenParameterlisten1);
  Item.Caption:=st;
  Item.Tag:=nr;
  Item.OnClick:=ParameterVarEingabeClick;
  DefinitionvonvariablenParameterlisten1.Add(Item);
  WinClr(gx('384:Definition ')+Stri(nr)+'='+st);
  WinSet(sx1(gx('385:Die Definition %1 wurde angelegt.'),Stri(nr)+'='+st));
  WinSet(gx('386:Unter Verwaltungen kann dieser Punkt ab sofort bearbeitet werden.'));
  WinSet(gx('387:Möchten Sie diesen Punkt jetzt aufrufen ?'));
  WinShowIcon(1,3,control);
  if control=0 then ParameterVarEingabeClick(Item);
end;

procedure TMain.ParameterVarEingabeClick(Sender: TObject);
var i : integer;
    Prg : TVarParameterAuswahl;
begin
  if CheckZugriffT(91)=false then exit;
  i:=(Sender as TMenuItem).Tag;
  Application.CreateForm(TVarParameterAuswahl,Prg);
  Prg.Run(i);
end;

procedure TMain.NeueDefinitionanlegen3Click(Sender: TObject);
var i,nr,control : integer;
    st : string;
    fs : TFilestream;
    Satz : ParaWerType;
    Item : TMenuItem;
    Stl: TStringList;                                                           //MD 26.02.2013
begin
  if CheckZugriffT(93)=false then exit;
  Stl:= TStringList.Create;                                                     //MD 26.02.2013
  Stl.Clear;                                                                    //MD 26.02.2013
  st:=InputBox(gx('388:Definition von Werten in Textform'),gx('389:Geben Sie einen Namen für die Liste an:'),'');
  st:=Strip(st);
  stl.Add(st);                                                                  //MD 26.02.2013
  nr:=0;
  for i:=1 to 99 do
    if FileExists(NormDirVz+'DEFWP'+Stri(i)+'.DES')=false   //##
      then begin nr:=i; break; end;
  if nr=0
    then begin ZurInfo(gx('390:Es ist keine Nummer mehr frei.')); exit; end;
  fs:=TFilestream.Create(NormDirVz+'DEFWP'+Stri(i)+'.DES',fmCreate or fmShareDenyNone); //##
  Clear(Satz,Sizeof(Satz));
  SetStlToBuffer(Satz.TextD,Sizeof(Satz.TextD),Stl);                            //MD 26.02.2013
  //SetStr(st,Satz.TextD,Sizeof(Satz.TextD));
  fs.Size:=0;
  fs.Write(Satz,Sizeof(Satz));   // 1.Satz an Pos=0 ist die Kennung
  fs.Free;
  Stl.Free;                                                                     //MD 26.02.2013

  Item:=TMenuItem.Create(DefinitionvonWertelisten1);
  Item.Caption:=st;
  Item.Tag:=nr;
  Item.OnClick:=ParameterWerEingabeClick;
  DefinitionvonWertelisten1.Add(Item);
  WinClr(gx('391:Definition ')+Stri(nr)+'='+st);
  WinSet(sx1(gx('392:Die Definition %1 wurde angelegt.'),Stri(nr)+'='+st));
  WinSet(gx('393:Unter Verwaltungen kann dieser Punkt ab sofort bearbeitet werden.'));
  WinSet(gx('394:Möchten Sie diesen Punkt jetzt aufrufen ?'));
  WinShowIcon(1,3,control);
  if control=0 then ParameterWerEingabeClick(Item);
end;

procedure TMain.ParameterWerEingabeClick(Sender: TObject);
var i : integer;
    Prg : TWertParameterAuswahl;
begin
  if CheckZugriffT(94)=false then exit;
  i:=(Sender as TMenuItem).Tag;
  Application.CreateForm(TWertParameterAuswahl,Prg);
  Prg.Run(i);
end;

procedure TMain.MehrerePANummerndern1Click(Sender: TObject);
begin
  TProbeManager.StaticDoPA_Nachtragen;
end;

procedure TMain.MehrerePB_NummerNachtragen();
const
  cOrdner = 'C:\TEMP\';
  cDatei= 'PB-Nummern.csv';
var
  I, mPruefSatzNr: integer;
  mLadisProbe : ProbenType;
  mPruefSatz: PruefType;
  mProbe : TProbe;
  s, mPiStr : string;
  mPB_NummerStr : string;
  mULfdNrStr : string;
  mPB_Nummer : int64;
  mULfdNr,
  mStatus,
  mErgebnis: integer;
  mErgebnisStr,
  mStatusStr: string;
  mInfo : TStringlistEx;
  mAnzOk : Integer;
  mAnzFehler : Integer;
  mCsvReader : TCsvReader;
begin
  if not FileExist(cOrdner + cDatei)
  then begin
    LadisMessage(cOrdner + cDatei +' ist nicht vorhanden!');
    exit;
  end;

  mAnzOk := 0;
  mAnzFehler := 0;
  mInfo := TStringlistEx.Create;
  mProbe := TProbe.Create();
  mCsvReader :=  TCsvReader.Create(nil);
  try
    mCsvReader.CommaSeparator := ';';
    mCsvReader.LoadFromFilename(cOrdner + cDatei);
    for I := 1 to mCsvReader.Linescount-1
    do begin
      try
        // PiNr;ULfd;alte PB-Nr.;Status
        // Status -> Optional
        // Ergebnis -> Optional
        // 2007020240;1;2007060193;1
        mPiStr := Trim(mCsvReader.GetValue('PiNr',i));
        if (mPiStr = '')
        then raise Exception.CreateFmt('Datei: %s -> Zeile: %d -> PI ist nicht gesetzt!', [cOrdner + cDatei, i]);

        if (not mProbe.LoadProbe(mPiStr))
        then raise Exception.CreateFmt('Datei: %s -> Zeile: %d -> PI nicht gefunden!', [cOrdner + cDatei, i]);

        mPB_NummerStr := Trim(mCsvReader.GetValue('alte PB-Nr.', i));
        if (Length(mPB_NummerStr) <> 10)
        or(not TryStrToInt64(mPB_NummerStr,mPB_Nummer))
        then raise Exception.CreateFmt('Datei: %s -> Zeile: %d -> PB-Nummer ist ungültig!', [cOrdner + cDatei, i]);

        mULfdNrStr := Trim(mCsvReader.GetValue('ULfd', i));
        if not TryStrToInt(mULfdNrStr, mULfdNr)or not(mULfdNr in [1..30])
        then raise Exception.CreateFmt('Datei: %s -> Zeile: %d -> ULfd ist nicht gesetzt!', [cOrdner + cDatei, i]);

        mStatus := -1;
        mStatusStr := Trim(mCsvReader.GetValue('Status', i));
        if (Trim(mStatusStr) <> '')
        then begin
          if not TryStrToInt(mStatusStr, mStatus)
          then raise Exception.CreateFmt('Datei: %s -> Zeile: %d -> Status ist nicht gesetzt!', [cOrdner + cDatei, i]);

          //TPruefStatus = ( psOffen, psFertig, psZu, psKorr, paAll);
          if not Math.InRange(mStatus,Integer(psOffen),Integer(psKorr))
          then raise Exception.CreateFmt('Datei: %s -> Zeile: %d -> Status (%d) ist ungültig!', [cOrdner + cDatei, i, mStatus]);
        end;//if

        mErgebnis := -1;
        mErgebnisStr := Trim(mCsvReader.GetValue('Ergebnis', i));
        if (Trim(mErgebnisStr) <> '')
        then begin
          if not TryStrToInt(mErgebnisStr, mErgebnis)
          then raise Exception.CreateFmt('Datei: %s -> Zeile: %d -> Ergebnis ist ungültig!', [cOrdner + cDatei, i]);
        end;//if

        if (Trim(mStatusStr) <> '')
        then begin
          if not TryStrToInt(mStatusStr, mStatus)
          then raise Exception.CreateFmt('Datei: %s -> Zeile: %d -> Status ist nicht gesetzt!', [cOrdner + cDatei, i]);

          //TPruefStatus = ( psOffen, psFertig, psZu, psKorr, paAll);
          if not Math.InRange(mStatus,Integer(psOffen),Integer(psKorr))
          then raise Exception.CreateFmt('Datei: %s -> Zeile: %d -> Status (%d) ist ungültig!', [cOrdner + cDatei, i, mStatus]);
        end;//if

        mLadisProbe := mProbe.LadisProbe;
        mLadisProbe.PruefAuftrag[mULfdNr].PBDat := DatumVali(Copy(mPB_NummerStr,5,2)+'.'+Copy(mPB_NummerStr,3,2)+'.20'+Copy(mPB_NummerStr,1,2));
        mLadisProbe.PruefAuftrag[mULfdNr].PBLfd := Vali(Copy(mPB_NummerStr,7,4));

        if (mStatus > -1)
        //Status setzen
        then mLadisProbe.PruefAuftrag[mULfdNr].Status:= mStatus;

        if (mErgebnis > -1)
        //Ergebnis setzen
        then mLadisProbe.PruefAuftrag[mULfdNr].PruefErgebnis := mErgebnis;

        mProbe.LadisProbe := mLadisProbe;
        if (mProbe.MonatJahr = 0)
        then begin
          SaveProbe(mProbe.SatzNr,mLadisProbe);
          mPruefSatzNr :=PruefVz.ReadStr(GetPruefKey(mLadisProbe.PIDat,mLadisProbe.PiLfd,mULfdNr));
          fSeek(fPruef,mPruefSatzNr);
          fRead(fPruef,mPruefSatz);
        end
        else begin
          OpenArchiv(mProbe.MonatJahr);
          SaveArProbe(mProbe.SatzNr, mLadisProbe);
          mPruefSatzNr :=ArPruefVz.ReadStr(GetPruefKey(mLadisProbe.PiDat,mLadisProbe.PiLfd,mULfdNr));
          fSeek(fArPruef, mPruefSatzNr);
          fRead(fArPruef,mPruefSatz);
        end;

        mPruefSatz.PbDat := mLadisProbe.PruefAuftrag[mULfdNr].PBDat;
        mPruefSatz.PbLfd := mLadisProbe.PruefAuftrag[mULfdNr].PBLfd;

        if (mStatus > -1)
        then mPruefSatz.Status:= mStatus;

        if (mErgebnis > -1)
        then mPruefSatz.GesamtErgebnis := mErgebnis;


        if (mProbe.MonatJahr = 0)
        then begin
          fSeek(fPruef,mPruefSatzNr);
          fWrite(fPruef,mPruefSatz);
        end
        else begin
          fSeek(fArPruef,mPruefSatzNr);
          fWrite(fArPruef,mPruefSatz);
        end;

        s := Format('PI: %s -> LfdNr: %d -> PB-Nr: %d gesetzt.',[mPiStr, mUlfdNr, mPB_Nummer]);

        if (mStatus > -1)
        then s := s + Format(' -> Status: %d gesetzt.',[mStatus]);

        if (mErgebnis > -1)
        then s := s + Format(' -> Ergebnis: %d gesetzt.',[mErgebnis]);

        mInfo.Add(s);
        Inc(mAnzOk);
      except
        on E : Exception
        do begin
          Inc(mAnzFehler);
          mInfo.Add(E.Message);
        end;
      end;//except
    end;//for

    mInfo.Insert(0,FormatDateTime('dd.mm.yyyy hh:nn:ss', now));
    mInfo.Insert(1,Format('Anzahl-Ok: %d',[mAnzOk]));
    mInfo.Insert(2,Format('Anzahl-Fehler: %d',[mAnzFehler]));
    mInfo.SaveToFile(cOrdner + 'PB-Nummern-Log.txt');
    LadisMessage('Aktion abgeschlossen -> Siehe: '+ cOrdner + 'PB-Nummern-Log.txt');
  finally
    mCsvReader.Free;
    mProbe.Free;
    mInfo.Free;
  end;
end;


//MD 22.09.2011 Beginn
procedure TMain.PBNummernachtragen1Click(Sender: TObject);
var PiSnr,Ulfd,PbSnr : integer;
    ArchivMj : TMonatJahr;
    Pist,Pbst : astring;
    PruefSatz : PruefType;
    ProbenSatz : ProbenType;
begin
  ArchivMj:=GetMonatJahr(InputBox('PB-Nummer nachtragen','In welchem Archiv (0=lfd)?',''));
  if ArchivMj=0
    then
    else
      if ArchivExists(ArchivMj)=false
        then begin ZurInfo('Archiv '+GiveMonatStr(ArchivMj)+' ex. nicht.'); exit; end
        else OpenArchiv(ArchivMj);

  repeat
    Pist:=Strip(InputBox('PB-Nummer nachtragen','PI-Nummer eingeben (10-stellig):',''));
    if Vali(Pist)=0 then exit;  // fertig

    if ArchivMj=0
      then PiSnr:=ProbPiVz.ReadStr(Pist)
      else PiSnr:=ArProbPiVz.ReadStr(Pist);
    if PiSnr>0
      then
        begin
          ULfd:=Vali(InputBox('PB-Nummer nachtragen','lfd. Zeile in dieser PI (1-30):',''));
          Pbst:=Strip(InputBox('PB-Nummer nachtragen','PB-Nummer eintragen :',''));
          if (Ulfd in [1..30]) and (Length(Pbst)=10)
            then
              begin
                if ArchivMj=0
                  then LoadProbe(PiSnr,ProbenSatz)
                  else LoadArProbe(PiSnr,ProbenSatz);

                ProbenSatz.PruefAuftrag[Ulfd].PBDat:=DatumVali(Copy(Pbst,5,2)+'.'+Copy(Pbst,3,2)+'.20'+Copy(Pbst,1,2));
                ProbenSatz.PruefAuftrag[Ulfd].PBLfd:=Vali(Copy(Pbst,7,4));
                Probensatz.PruefAuftrag[Ulfd].Status:= 1; //Status auf erfasst setzen
                if ArchivMj=0
                  then SaveProbe(PiSnr,ProbenSatz)
                  else SaveArProbe(PiSnr,ProbenSatz);
                if ArchivMj=0
                  then
                    PbSnr:=PruefVz.ReadStr(GetPruefKey(ProbenSatz.PIDat,ProbenSatz.PiLfd,ULfd))
                  else
                    PbSnr:=ArPruefVz.ReadStr(GetPruefKey(ProbenSatz.PiDat,ProbenSatz.PiLfd,ULfd));
                if ArchivMj=0
                  then
                    begin
                      fSeek(fPruef,PbSnr);
                      fRead(fPruef,PruefSatz);
                    end
                  else
                    begin
                      fSeek(fArPruef,PbSnr);
                      fRead(fArPruef,PruefSatz);
                    end;
                PruefSatz.PbDat:=ProbenSatz.PruefAuftrag[Ulfd].PBDat;
                PruefSatz.PbLfd:=ProbenSatz.PruefAuftrag[Ulfd].PBLfd;
                PruefSatz.Status:= 1;
                if ArchivMj=0
                  then
                    begin
                      fSeek(fPruef,PbSnr);
                      fWrite(fPruef,PruefSatz);
                    end
                  else
                    begin
                      fSeek(fArPruef,PbSnr);
                      fWrite(fArPruef,PruefSatz);
                    end;
              end;

        end;
  until false;
end;
//MD 22.09.2011 Ende

//XF 28.09.2016 Beginn
procedure prcDoPBAustauch(aArchivMj : TMonatJahr;
                          aPIst,
                          aPBst,
                          aNeuPBst : astring);
var
  PiSnr, PbSnr, j, ii, PBFound : integer;
  PBAltDatum, PBNeuDatum : TTag;
  PruefSatz : PruefType;
  ProbenSatz : ProbenType;
  mProbe: TProbe;
  mPrArr: PruefArraySatznrType;
  mAbgeschlossen : Boolean;
begin
  if aArchivMj>0
    then OpenArchiv(aArchivMj);

  if aArchivMj=0
    then PiSnr:=ProbPiVz.ReadStr(aPIst)
    else PiSnr:=ArProbPiVz.ReadStr(aPIst);

  if PiSnr=0 then
  begin
    trace('PB-Austauschen; [PI:'+aPIst+']; [AltPB:'+aPBst+']; [NeuPB:'+aNeuPBst+']; [PI nicht gefunden]');
  end
  else begin
    //ULfd:=Vali(InputBox('PB-Nummer nachtragen','lfd. Zeile in dieser PI (1-30):',''));
    //
    PBAltDatum := DatumVali(Copy(aPBst,5,2)+'.'+Copy(aPBst,3,2)+'.20'+Copy(aPBst,1,2));
    PBNeuDatum := DatumVali(Copy(aNeuPBst,5,2)+'.'+Copy(aNeuPBst,3,2)+'.20'+Copy(aNeuPBst,1,2));
    if aArchivMj=0
      then LoadProbe(PiSnr,ProbenSatz)
      else LoadArProbe(PiSnr,ProbenSatz);
    //
    PBFound := 0;
    ii := 1;
    repeat
      if (ProbenSatz.PruefAuftrag[ii].Art > 0) then
      begin
        if ((PBAltDatum = ProbenSatz.PruefAuftrag[ii].PBDat) and
           (Vali(Copy(aPBst,7,4)) = ProbenSatz.PruefAuftrag[ii].PBLfd))
        then begin
          PBFound := 1;
          ProbenSatz.PruefAuftrag[ii].PBDat := PBNeuDatum;
          ProbenSatz.PruefAuftrag[ii].PBLfd := Vali(Copy(aNeuPBst,7,4));

          if(Probensatz.PruefAuftrag[ii].Status < 1)
          then Probensatz.PruefAuftrag[ii].Status:= 1; //Status auf erfasst setzen

          trace('PB-Austauschen; [PI:'+aPIst+']; [AltPB:'+aPBst+']; [NeuPB:'+aNeuPBst+']; [ProbenSatz ausgetauscht]');

          if aArchivMj=0
          then PbSnr:=PruefVz.ReadStr(GetPruefKey(ProbenSatz.PIDat, ProbenSatz.PiLfd, ii))
          else PbSnr:=ArPruefVz.ReadStr(GetPruefKey(ProbenSatz.PiDat, ProbenSatz.PiLfd, ii));

          if aArchivMj=0
          then begin
            fSeek(fPruef, PbSnr);
            fRead(fPruef, PruefSatz);
          end
          else begin
            fSeek(fArPruef, PbSnr);
            fRead(fArPruef, PruefSatz);
          end;

          PruefSatz.PbDat := ProbenSatz.PruefAuftrag[ii].PBDat;
          PruefSatz.PbLfd := ProbenSatz.PruefAuftrag[ii].PBLfd;

          if(PruefSatz.Status < 1)
          then PruefSatz.Status:= 1;

          if aArchivMj=0
          then begin
            fSeek(fPruef, PbSnr);
            fWrite(fPruef, PruefSatz);
          end
          else begin
            fSeek(fArPruef, PbSnr);
            fWrite(fArPruef, PruefSatz);
          end;

          trace('PB-Austauschen; [PI:'+aPIst+']; [AltPB:'+aPBst+']; [NeuPB:'+aNeuPBst+']; [PruefSatz ausgetauscht]');

        end;
      end;
      ii := ii + 1;
    until ((PBFound > 0) or (ii > MaxPruefAuftrag));

    if (PBFound > 0)
    then begin
      if (aArchivMj > 0)
      then SaveArProbe(PiSnr,ProbenSatz)
      else SaveProbe(PiSnr,ProbenSatz);

//      mProbe:= TProbe.Create;
//      try
//        mProbe.LadisProbe := ProbenSatz;
//        mAbgeschlossen := mProbe.EvalAbschluss(false); //false -> aAbschlussWennKeineAnalysenVorhanden
//        ProbenSatz := mProbe.LadisProbe;
//
//        if mAbgeschlossen
//        then ProbenSatz.Abgeschlossen := 1;
//
//        if (aArchivMj > 0)
//        then SaveArProbe(PiSnr,ProbenSatz)
//        else begin
//          if (ProbenSatz.Abgeschlossen = 1)
//          then begin
//            Clear(mPrArr, Sizeof(mPrArr));
//            for j := 1 to MaxPruefAuftrag
//            do begin
//              if (Probensatz.PruefAuftrag[j].Art > 0)
//              then mPrArr[j] := PruefVz.ReadStr(GetPruefKey(Probensatz.PiDat, Probensatz.PiLfd, j));
//            end; //for
//
//            DelOffen(PiSnr, Probensatz, mPrArr);
//            AddArchiv(ProbenSatz, mPrArr);
//          end
//          else SaveProbe(PiSnr,ProbenSatz);
//        end;
//      finally
//        mProbe.Free;
//      end;
    end;//if
    //
  end;
  //
end;

procedure TMain.PBNummeraustauschen1Click(Sender: TObject);
var ArchivMj : TMonatJahr;
    PBAltDatum, PBNeuDatum : TTag;
    Pist, Pbst, PbNeust,s : astring;
    fnStl : TStringlist;
    h : integer;
begin
  ArchivMj:=GetMonatJahr(InputBox('PB-Nummer austauschen','In welchem Archiv (0=lfd)?',''));
  if ArchivMj > 0 then
  begin
    if ArchivExists(ArchivMj)=false then
    begin
      ZurInfo('Archiv '+GiveMonatStr(ArchivMj)+' ex. nicht.');
      exit;
    end;
  end;
  //
  Pist:=Strip(InputBox('PB-Nr Liste in einer Datei','Lesen die PB aus «C:\TEMP\AUSTAUSCH_PBLISTE.TXT»?','Nein'));
  if ((Pist= 'Nein') or ((Pist= 'nein'))) then
  begin
    repeat
      Pist:=Strip(InputBox('PB-Nummer nachtragen','PI-Nummer eingeben (10-stellig):',''));
      if Vali(Pist)=0 then exit;  // fertig
      if Length(Pist) <> 10 then exit;

      Pbst:=Strip(InputBox('PB-Nummer nachtragen','Alt PB-Nummer eintragen (10-stellig):',''));
      if Vali(Pbst)=0 then exit;  // fertig
      if Length(Pbst) <> 10 then exit;

      PbNeust:=Strip(InputBox('PB-Nummer nachtragen','Neu PB-Nummer eintragen (10-stellig):',''));
      if Vali(PbNeust)=0 then exit;  // fertig
      if Length(PbNeust) <> 10 then exit;

      prcDoPBAustauch(ArchivMj, Pist, Pbst, PbNeust);
    until false;
  end
  else
  begin
    if ((Pist= 'Ja') or ((Pist= 'ja'))) then
      begin
      //
      // Die PBListe aus eine Datei lesen...
      //  Struktur: PI-Nr ; Aktuell-PB ; Neu-PB
      //  Beispiel: 1609050390;1609261367;1609210928
      //
      if (FileExists('C:\TEMP\AUSTAUSCH_PBLISTE.TXT') = false) then exit;
      fnStl:=TStringlist.Create;
      try
        fnStl.LoadFromFile('C:\TEMP\AUSTAUSCH_PBLISTE.TXT');
        for h:=0 to fnStl.Count-1 do
        begin
          s := Trim(fnStl[h]);
          if (Length(s) = 32) then
          begin
            Pist    := Copy(s, 1, 10);
            Pbst    := Copy(s,12,10);
            PbNeust := Copy(s, 23,10);
            //
            prcDoPBAustauch(ArchivMj, Pist, Pbst, PbNeust);
          end;
        end;
      finally
        fnStl.Free;
      end;
      ZurInfo('Prozess fertig!');
    end;
  end;
  //
end;
//XF 28.09.2016 Ende

procedure TMain.PIInfosauslesen1Click(Sender: TObject);
    var snr, control : integer;
        PruefSatz : PruefType;
begin
  repeat
    snr:=vali(InputBox('PI-Nr ändern','Welche Satznr ansehen?',''));
    if snr=0 then exit;
    fseek(fPruef, snr);
    fread(fPruef,Pruefsatz);

    WinClr('PI-Infos');
    WinSet('SatzNr  : '+Stri(snr));
    WinSet('PI-Datum: '+DatumStri(PruefSatz.PiDat));
    WinSet('PI-Lfd  : '+Stri(PruefSatz.PiLfd));
    WinSet('PI-ULfd : '+Stri(PruefSatz.ULfd));
    WinSet('PB-Datum: '+DatumStri(PruefSatz.PbDat));
    WinSet('PB-Lfd  : '+Stri(PruefSatz.PbLfd));
    WinSet('PA-Nr   : '+Stri(PruefSatz.PaNr));
    WinSet('Analyse : '+Stri(PruefSatz.Analyseart));
    WinShowIcon(0,1,control);

  until false;
end;

//
//XF Export PI-Nr Daten : PROB + PRUEF
// 22.09.2016 -- Beginn
procedure TMain.PINRFileExport1Click(Sender: TObject);
    var snr, sn, control : integer;
        Probensatz : ProbenType;
        PruefSatz : PruefType;
        dirMJ : string;
        piFound : integer;
        fsX, fsY : TFilestream;

    procedure StartPieingabe(st:string);
    var i, jj : integer;
        mj : TMonatJahr;
        fs : TFilestream;
    begin
      sn:=ProbPiVz.ReadStr(st);  // 10-stell. PI-Schlüssel
      if sn>0 then
      begin
        dirMJ := 'C:\TEMP\PROB_0000_' + st + '.TMP';
        fs:=TFilestream.Create(dirMJ, fmOpenReadWrite or fmCreate or fmShareDenyNone);
        try
          fs.Size:=0;
          LoadProbe(sn,Probensatz);
          fs.Write(ProbenSatz,Sizeof(ProbenSatz));
          if Assigned(fsX) then
            fsX.Write(ProbenSatz,Sizeof(ProbenSatz));
        finally
          fs.Free;
        end;
        //
        dirMJ := 'C:\TEMP\PRUF_0000_' + st + '.TMP';
        fs:=TFilestream.Create(dirMJ, fmOpenReadWrite or fmCreate or fmShareDenyNone);
        try
          fs.Size:=0;
          for i := 1 to MaxPruefAuftrag do
          begin
            if Probensatz.PruefAuftrag[i].Art > 0 then
            begin
              getPruefung(Probensatz.PIDat,Probensatz.PILfd,i,PruefSatz);
              fs.Write(PruefSatz,Sizeof(PruefSatz));
              if Assigned(fsY) then
                fsY.Write(PruefSatz,Sizeof(PruefSatz));
            end;
          end;
        finally
          fs.Free;
        end;
        piFound:=1;
      end
      else
      begin
        mj:=GetMJ(Vali(Copy(st,3,2)),2000+Vali(Copy(st,1,2)));
        for i:=0 to 11 do      // max 1 Jahr rückwärts durchsuchen
          if ArchivExists(mj-i) then
          begin
            OpenArchiv(mj-i);
            sn:=ArProbPiVz.ReadStr(st);
            if sn>0 then
            begin
              dirMJ := 'C:\TEMP\PROB_' + Copy(st,1,2) + Copy(st,3,2) + '_' + st + '.TMP';
              fs:=TFilestream.Create(dirMJ, fmOpenReadWrite or fmCreate or fmShareDenyNone);
              fs.Size:=0;
              LoadArProbe(sn,Probensatz);
              fs.Write(ProbenSatz,Sizeof(ProbenSatz));
              fs.Free;
              //
              dirMJ := 'C:\TEMP\PRUF_' + Copy(st,1,2) + Copy(st,3,2) + '_' + st + '.TMP';
              fs:=TFilestream.Create(dirMJ, fmOpenReadWrite or fmCreate or fmShareDenyNone);
              fs.Size:=0;
              for jj:=1 to MaxPruefAuftrag do
              begin
                if (Probensatz.PruefAuftrag[jj].Art>0) then
                begin
                  sn:=ArPruefVZ.ReadStr(GetPruefKey(Probensatz.PiDat,Probensatz.PiLfd,jj));
                  if (sn>0) then
                  begin
                    fSeek(fArPruef,sn);
                    fRead(fArPruef,PruefSatz);
                    fs.Write(PruefSatz,Sizeof(PruefSatz));
                  end;
                end;
              end;
              fs.Free;
              //
              piFound:=1;
              exit;  // gefunden, Eingabe durchführen
            end;
          end;
      end;
    end;
begin
  repeat
    snr:=vali(InputBox('PI-Nr Exportieren','Welche PI-Nr?',''));
    if snr=0 then exit;
    piFound := 0;

    if (snr>0) then
    begin
      StartPieingabe(Stri(snr));
    end
    else
    begin
      fsX:=TFilestream.Create('C:\TEMP\PROBxx.TMP', fmOpenReadWrite or fmCreate or fmShareDenyNone);
      fsY:=TFilestream.Create('C:\TEMP\PRUFyy.TMP', fmOpenReadWrite or fmCreate or fmShareDenyNone);
      fsX.Size:=0;
      fsY.Size:=0;
      StartPieingabe('1609010128');
      StartPieingabe('1609010249');
      {
      StartPieingabe('1609020281');
      StartPieingabe('1609020283');
      }
      fsX.Free;
      fsY.Free;
    end;

    if (piFound = 0) then
      ZurInfo('Diese PI-Nummer existiert nicht!')
    else
      ZurInfo('Exported!');

  until false;
end;
procedure TMain.PIpruefenClick(Sender: TObject);
begin
  TPA_InfoForm.Create(Application).Show;
end;

//XF 22.09.2016 -- Ende
//

procedure TMain.DefinitionZusatztexteClick(Sender: TObject);
var Nr : integer;
    st,fn : string;
    fs : TFilestream;
    Satz : ZusatztextType;
    Prg : TZusatztextAuswahl;
begin
  if CheckZugriffT(96)=false then exit;
  Nr:=0; st:='';
  if Sender=Lagerraum1 then begin Nr:=izuLagerraum; st:=gx('395:Lagerräume'); end;
  if Sender=Vermittler1 then begin Nr:=izuVermittler; st:=gx('396:Vermittler'); end;
  if Sender=Laborbereiche2 then begin Nr:=izuLaborbereich; st:=gx('397:Laborbereiche'); end;
  if Sender=Pruefleiter then begin Nr:=izuPruefleiter; st:=gx('398:Prüfleiter'); end;
  if Sender=Herkunftsland then begin Nr:=izuHerkunftsland; st:=gx('399:Herkunftsländer'); end;
  if Sender=Verpackung1 then begin Nr:=izuVerpackung; st:=gx('400:Verpackung'); end;
  if Sender=Sicherung1 then begin Nr:=izuSicherung; st:=gx('401:Verschlusssicherung'); end;
  if Sender=Transporteure then begin Nr:=izuTransporteur; st:=gx('402:Transporteure'); end;
  if Sender=NUangefordertper1 then begin Nr:=izuNuAngefordert; st:=gx('403:NU angefordert per...'); end;

  if Nr=0 then exit;
  fn:=NormDirVz+'DEFZU'+Stri(Nr)+'.DES';  //##
  if FileExists(fn)=false
    then
      begin
        fs:=TFilestream.Create(fn,fmCreate or fmShareDenyNone);
        Clear(Satz,Sizeof(Satz));
        SetStr(st,Satz.TextD,Sizeof(Satz.TextD));  // Listenname eintragen
        fs.Size:=0;
        fs.Write(Satz,Sizeof(Satz));   // 1.Satz an Pos=0 ist die Kennung
        fs.Free;
      end;
  Application.CreateForm(TZusatztextAuswahl,Prg);
  Prg.Run(Nr);
end;



procedure TMain.DefinitionvonAVersionsTexten1Click(Sender: TObject);
var
  I: integer;
begin
  for I := 0 to Screen.FormCount-1 do
  begin
    if (Screen.Forms[i] is TA_VersionTextForm) then
    begin
      Screen.Forms[i].BringToFront;
      Screen.Forms[i].WindowState := TWindowState.wsNormal;
      exit;
    end;
  end;

  TA_VersionTextForm.Create(Application).Show;
end;

procedure TMain.DefinitionvonMethoden1Click(Sender: TObject);
var Prg : TDefMethodenAuswahl;
begin
  if CheckZugriffT(50)=false then exit;
  Application.CreateForm(TDefMethodenAuswahl,Prg);
  Prg.Run;
end;

procedure TMain.DefinitionvonStrukturen1Click(Sender: TObject);
var Prg : TStrukturAuswahl;
begin
  //if CheckZugriffT(17)=false then exit; Anwahl immer erlauben
  Application.CreateForm(TStrukturAuswahl,Prg);
  Prg.Run;
end;

procedure TMain.SuchTest1Click(Sender: TObject); {##}
var Match : TMatchAuswahl;
    st : string;
    i,nr,Listnr : integer;
begin
  repeat
    nr:=ValNr(InputBox('Suchtest','Match-Funktion (1-50):',''));
    if nr=0 then exit;
    if nr in [10..12]
      then
        begin
          Listnr:=ValNr(InputBox('Suchtest','Liste-Nr :',''));
          if ListNr=0 then exit;
        end
      else ListNr:=0;
    st:=''; //InputBox('Suchtest','Textvorgabe','');

    Application.CreateForm(TMatchAuswahl,Match);
    Match.SuchStr:=st;
    Match.Init(nr,Listnr);  // Listennummer
    Match.ShowModal;
    i:=Match.SuchNummer;
    st:=Match.SuchStr;
    Match.Free;
    ZurInfo('Suchergebnis: '+Stri(i)+' / '+st);
  until false;
end;                                             {##}

procedure TMain.Mitarbeiterverwaltung1Click(Sender: TObject);
var Prg : TLegAuswahl;
begin
  if CheckZugriffT(3)=false then exit;
  Application.CreateForm(TLegAuswahl,Prg);
  Prg.Run;
end;

procedure TMain.FernsteuerungClick(Sender: TObject);
var i,control : integer;
    fn,st : astring;
begin
  fn:='FERNPC.EXE';                                          //##
  if Sender=FernsteuerungSuhling1 then fn:='FERNPC.EXE';     //##
  if Sender=FernsteuerungBremen1 then fn:='FERNPC13.EXE';    //##
  if Sender=AlternativeFernsteuerung1 then fn:='FERNPC9.EXE';//##
  if FileExists(fn)
    then
      begin
        ZurInfo(gx('404:Im nächsten Schritt wird das Fernsteuerungsmodul gestartet.')+#13+
                gx('405:Sie müssen Online im Internet sein, falls das Internet nicht automatisch geöffnet wird.'));
        WinExec(PAnsiChar(fn),SW_SHOWNORMAL);
        Sleep(1000);
      end
    else
      begin
        WinClr(gx('406:Fernsteuerung'));
        WinSet(gx('407:Das Programm ')+fn+gx('408: fehlt im Arbeitsverzeichnis.'));
        WinSet(gx('409:Soll es zunächst aus dem Internet geladen werden ?'));
        WinShowIcon(3,1,control);
        if control=0
          then
              if FileExists('INTERUP.EXE')     //##
                then
                  begin
                    st:=fn;
                    i:=Pos('.',st); if i>0 then Delete(st,i,255);
                    WinExec(PAnsiChar('INTERUP.EXE /U='+st),SW_SHOWNORMAL);  //##
                    Sleep(1000);
                  end
                else ZurInfo(gx('410:Die Datei INTERUP.EXE fehlt im Arbeitsverzeichnis.'));
      end;
end;

procedure TMain.Sprachen2Click(Sender: TObject);
var k,mx : integer;
    fn,hsp : string;
    StlO : TStringlist;
    StlL : TStringlist;
    StlF : TStringlist;
    Grid : TGridSprache;
begin
  if CheckZugriffT(87)=false then exit;
  fn:=OrigDirVz+'LANG_ORG.TXT';   //##
  if FileExists(fn)=false
    then
      begin
        ZurInfo('Zur Übersetzung fehlt die Datei LANG_ORG.TXT im Verzeichnis '+OrigDirVz); //##
        exit;
      end;
  hsp:=Ups(Strip(Inputbox(gx('411:Sprache bearbeiten'),gx('412:Welche Sprache bearbeiten?'),gx('413:EN'))));
  if not(Length(hsp) in [2,3]) then begin ZurInfo(gx('414:ungültiges Sprachenkürzel')); exit; end;
  StlO:=TStringlist.Create;
  StlL:=TStringlist.Create;
  StlF:=TStringlist.Create;
  StlO.LoadFromFile(fn);  // Originaleinträge aus der Programmierung
  fn:=OrigDirVz+'L_FUNDST.TXT';   //##
  if FileExists(fn)
    then StlF.LoadFromFile(fn);
  fn:=OrigDirVz+'LANG_'+hsp+'.TXT'; //##
  if FileExists(fn)=false
    then StlO.SaveToFile(fn);
  StlL.LoadFromFile(fn);
  for k:=StlL.Count to StlO.Count-1 do
    StlL.Add(StlO[k]);  // alle neuen, noch fehlenden Strings übernehmen
  mx:=StlO.Count;
  if StlL.Count>mx then mx:=StlL.Count;
  if StlF.Count>mx then mx:=StlF.Count;
  for k:=StlF.Count to mx-1 do StlF.Add('*');
  for k:=StlO.Count to mx-1 do StlO.Add('*');
  for k:=StlL.Count to mx-1 do StlL.Add('');
  StlL[0]:=hsp;  // Kennung merken, z.B. EN

  Application.CreateForm(TGridSprache,Grid);
  Grid.SetAnzahl(mx-1);
  Grid.Grid.Cells[0,0]:=gx('415:Nr.');
  Grid.Grid.Cells[1,0]:=gx('416:Fundstelle');
  Grid.Grid.Cells[2,0]:=gx('417:Original');
  Grid.Grid.Cells[3,0]:=gx('418:Sprache ')+hsp;
  for k:=1 to mx-1 do
    begin
      Grid.Grid.Cells[0,k]:=Stri(k)+'.';
      Grid.Grid.Cells[1,k]:=StlF[k];
      Grid.Grid.Cells[2,k]:=StlO[k];
      Grid.Grid.Cells[3,k]:=StlL[k];
      if Length(Grid.Grid.Cells[3,k])=0
        then Grid.Grid.Cells[3,k]:=Grid.Grid.Cells[2,k]; // aus dem Original übernehmen, falls noch nicht ex.
    end;
  Grid.ShowModal;
  if Grid.Ergebnis=1
    then
      begin
        for k:=1 to mx-1 do
          begin
            StlF[k]:=Grid.Grid.Cells[1,k];
            StlO[k]:=Grid.Grid.Cells[2,k];
            StlL[k]:=Grid.Grid.Cells[3,k];
          end;
        if ValNr(LizPrgNummer)=9999
          then
            begin
              StlF.SaveToFile(OrigDirVz+'L_FUNDST.TXT');  //##
              StlO.SaveToFile(OrigDirVz+'LANG_ORG.TXT');  //##
            end;
        StlL.SaveToFile(fn);  // dieses ist die geänderte Sprachendatei
      end;
  Grid.Free;
  StlF.Free;
  StlO.Free;
  StlL.Free;
end;

procedure TMain.Sprachen3Click(Sender: TObject);
var i,j1,j2,k,mx : integer;
    fn,hsp : string;
    s1,s2 : string;
    StlO : TStringlist;
    StlL : TStringlist;
    StlF : TStringlist;
const mxl=100;
const Leerfeld:array [1..mxl] of integer = (1231,1232,358,1481,356,241,296,1509,1510,
               211,100,3248,3289,3286,1251,1339,1368,1397,2351,2376,3373,1736,1566,
               2615,2468,2729,2824,2964,2750,2769,
               2969,2967,3032,2809,2837,2499,2508,2509,2834,850,
               4744,2448,2446,2523,2986,2991,3009,3023,3024,3044,
               3061,3067,3065,3098,3099,2717,5032,5033,5097,5155,
               5156,5157,5158,5159,5160,5161,5162,5163,5164,5166,
               5167,5168,5169,5170,5171,5172,5173,5175,5176,5177,
               5178,5179,5180,5181,5184,5185,5186,5189,5190,5191,
               5192,5193,5194,5195,5196,0,0,0,0,0);
begin
  if CheckZugriffT(87)=false then exit;
  if (Vali(LizPrgNummer)<>11001) and (Legitimation>=0) then exit; // nur Willers und ich oder Ausnahme
  fn:=OrigDirVz+'LANG_ORG.TXT';   //##
  if FileExists(fn)=false
    then
      begin
        ZurInfo('Zur Übersetzung fehlt die Datei LANG_ORG.TXT im Verzeichnis '+OrigDirVz); //##
        exit;
      end;
  hsp:=Ups(Strip(Inputbox('Sprache bearbeiten','Welche Sprache bearbeiten?','EN')));
  if not(Length(hsp) in [2,3]) then begin ZurInfo(gx('414:ungültiges Sprachenkürzel')); exit; end;
  StlO:=TStringlist.Create;
  StlL:=TStringlist.Create;
  StlF:=TStringlist.Create;
  StlO.LoadFromFile(fn);  // Originaleinträge aus der Programmierung
  fn:=OrigDirVz+'L_FUNDST.TXT';   //##
  if FileExists(fn)
    then StlF.LoadFromFile(fn);
  fn:=OrigDirVz+'LANG_'+hsp+'.TXT'; //##
  if FileExists(fn)=false
    then StlO.SaveToFile(fn);
  StlL.LoadFromFile(fn);
  for k:=StlL.Count to StlO.Count-1 do
    StlL.Add(StlO[k]);  // alle neuen, noch fehlenden Strings übernehmen
  mx:=StlO.Count;
  if StlL.Count>mx then mx:=StlL.Count;
  if StlF.Count>mx then mx:=StlF.Count;
  for k:=StlF.Count to mx-1 do StlF.Add('*');
  for k:=StlO.Count to mx-1 do StlO.Add('*');
  for k:=StlL.Count to mx-1 do StlL.Add('');
  StlL[0]:=hsp;  // Kennung merken, z.B. EN
  for i:=1 to mxl do
    if Leerfeld[i]>0
      then
        begin
          k:=Leerfeld[i];
          StlL[k]:='';
          StlO[k]:='';
          StlF[k]:='*frei*';  //##
        end;
  for k:=1 to StlL.Count-1 do
    begin
      s1:=StlO[k];
      s2:=StlL[k];
      j1:=0; j2:=0;
      for i:=1 to Length(s1) do
        if Copy(s1,i,1)=' ' then j1:=i else break;
      for i:=1 to Length(s2) do
        if Copy(s2,i,1)=' ' then j2:=i else break;
      if j1>j2
        then s2:=Space(j1-j2)+s2;  // vorne die fehlenden Leerzeichen einfügen
      j1:=0; j2:=0;
      for i:=Length(s1) downto 1 do
        if Copy(s1,i,1)=' ' then j1:=j1+1 else break;
      for i:=Length(s2) downto 1 do
        if Copy(s2,i,1)=' ' then j2:=j2+1 else break;
      if j1>j2
        then s2:=s2+Space(j1-j2);  // vorne die fehlenden Leerzeichen einfügen
      StlL[k]:=s2;  // evtl. veränderten String wieder speichern
    end;
  StlL.SaveToFile(fn);  // dieses ist die geänderte Sprachendatei
  if ValNr(LizPrgNummer)=9999
    then
      begin
        StlF.SaveToFile(OrigDirVz+'L_FUNDST.TXT');  //##
        StlO.SaveToFile(OrigDirVz+'LANG_ORG.TXT');  //##
      end;
  StlF.Free;
  StlO.Free;
  StlL.Free;
end;

procedure TMain.ImportvonKundendaten1Click(Sender: TObject);
type OldKundenType = record
                  Nummer     : integer;
                  Kategorie  : integer;  // 0..99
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
                  Lieferadresse : record
                                      Firma      : char40;
                                      Zusatz     : char30;
                                      Strasse    : char30;
                                      LandKz     : char3;
                                      Plz        : char10;
                                      Ort        : char30;
                                  end;
                  Rechnungadresse : record
                                      Firma      : char40;
                                      Zusatz     : char30;
                                      Strasse    : char30;
                                      LandKz     : char3;
                                      Plz        : char10;
                                      Ort        : char30;
                                  end;
                  Berichtadresse : record
                                      Firma      : char40;
                                      Zusatz     : char30;
                                      Strasse    : char30;
                                      LandKz     : char3;
                                      Plz        : char10;
                                      Ort        : char30;
                                  end;
                  IsdnZugriff : array[1..10] of record
                                                  IsdnNummer : char20;
                                                  AnsprechZ  : byte; // 0=Haupt,1..10
                                              end;
                  Ansprechpartner : array [1..10] of record
                                                         Anrede  : char4;
                                                         Titel   : char30;
                                                         Vorname : char30;
                                                         Name    : char30;
                                                         Telefon : char20;
                                                         Telefax : char20;
                                                         Handy   : char20;
                                                         eMail   : char40;
                                                         Briefanrede : char40;
                                                         Notiz : array [1..266] of char;
                                                     end;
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
                  Sonstiges  : array [1..100] of byte;
                  Notizen    : array [1..200] of char;
                  Sonderkz1  : integer;  // 1:k.B. statt n.n.
                  Sonderkz2  : integer;  // 1:keine Ergebnis-Darstellung
                  Sprache    : byte;     // 0=deutsch, 1=englisch
                  Internet   : char60;
                  PreisKategorie : byte;  // 1-10
                  Sperrflag  : byte;  // 0=offen, 1=gesperrt, 2=noch kein Kunde
                  Mwstkz     : byte;  // 0=ohne, 1=mit MWSt
                  RabattProzent : byte;
                  SkontoTage : word;
                  SkontoProzent : word;
                  NettoTage  : word;
                  Land       : char20;
                  RgLand     : char20;
                  BeLand     : char20;
                  LiLand     : char20;
                  UmstId     : char20;
                  FaktuNotizen : array [1..400] of char;
                  PruefberichtNotizen : array [1..400] of char;
                  ProbeneingangNotizen : array [1..800] of char; // 800Bytes ab 6.7.04
                  BinKuLiNr  : char16;
                  Zusatz2    : char40;
                  Deaktiviert: byte;    // ab 14.11.2005 Wunsch von Antje
                  PollenInfoDatum : TTag; // ab 11.07.2006
                  PBstempeln : byte;      // ab 19.07.2006 Fr. Richards
                  KKuerzel    : char30;   // ab 04.11.06 bei Kunden
                  KStrasse    : char40;
                  BerichtPdfEmail : array [1..400] of char;
                  PbPdfStattPi: byte;    // ab 12.03.08
                  UmstIdAltern : char40; // ab 02.09.08
                  LetztesAusgabeDatum : TTag;
                  Vermittler : integer;  // ab 12.04.2010
                  FaktuNotizen2 : array [1..400] of char;         // 03.02.2011
                  PaNotizen  : array [1..400] of char;  // 03.02.2011
                  Reserve    : array [9474..10000] of byte;
                end;
var z,sn,control : integer;
    b : boolean;
    OldKuSatz : OldKundenType;
    KuSatz : KundenType;
    fs : TFilestream;
    Stl : TStringlist;
begin
  WinClr('Kundendaten einlesen');
  WinSet('Achtung!');
  WinSet('Die bisher vorhandenen Kunden werden nur in einigen Feldern aktualisiert!');
  WinSet('Sind Sie sicher ?');
  WinShowIcon(3,3,control);
  if control<>0 then exit;
  try
  fs:=TFilestream.Create(NormDirVz+'OLDKUNDEN.DES',fmOpenRead or fmShareDenyNone);
  except
   ZurInfo('Die Datei OLDKUNDEN.DES existiert nicht.');
   exit;
  end;
  Clear(KuSatz,Sizeof(KuSatz));
  z:=0;
  while fs.Position<fs.Size do
    begin
      fs.Read(OldKuSatz,Sizeof(OldKuSatz));
      sn:=KundenNrVz.ReadInt(OldKuSatz.Nummer);
      if sn>0
        then
          begin
            LoadKunde(sn,KuSatz);
            {KuSatz.Nummer:=OldKuSatz.Nummer;
            KuSatz.Kategorie_:=OldKuSatz.Kategorie;
                  KuSatz.LKuerzel   :=OldKuSatz.LKuerzel;
                  KuSatz.Firma      :=OldKuSatz.Firma;
                  KuSatz.Zusatz1    :=OldKuSatz.Zusatz1;
                  KuSatz.LStrasse   :=OldKuSatz.LStrasse;
                  KuSatz.LandKz     :=OldKuSatz.LandKz;
                  KuSatz.Plz        :=OldKuSatz.Plz;
                  KuSatz.Ort        :=OldKuSatz.Ort;
                  KuSatz.Postfach   :=OldKuSatz.Postfach;
                  KuSatz.PostfachPlz:=OldKuSatz.PostfachPlz;
                  KuSatz.Telefon    :=OldKuSatz.Telefon;
                  KuSatz.Telefax    :=OldKuSatz.Telefax;
                  KuSatz.eMail      :=OldKuSatz.eMail;
                  KuSatz.Lieferadresse.Firma:=OldKuSatz.Lieferadresse.Firma;
                  KuSatz.Lieferadresse.Zusatz:=OldKuSatz.Lieferadresse.Zusatz;
                  KuSatz.Lieferadresse.Strasse:=OldKuSatz.Lieferadresse.Strasse;
                  KuSatz.Lieferadresse.LandKz:=OldKuSatz.Lieferadresse.LandKz;
                  KuSatz.Lieferadresse.Plz:=OldKuSatz.Lieferadresse.Plz;
                  KuSatz.Lieferadresse.Ort:=OldKuSatz.Lieferadresse.Ort;

                  KuSatz.Rechnungadresse.Firma:=OldKuSatz.Rechnungadresse.Firma;
                  KuSatz.Rechnungadresse.Zusatz:=OldKuSatz.Rechnungadresse.Zusatz;
                  KuSatz.Rechnungadresse.Strasse:=OldKuSatz.Rechnungadresse.Strasse;
                  KuSatz.Rechnungadresse.LandKz:=OldKuSatz.Rechnungadresse.LandKz;
                  KuSatz.Rechnungadresse.Plz:=OldKuSatz.Rechnungadresse.Plz;
                  KuSatz.Rechnungadresse.Ort:=OldKuSatz.Rechnungadresse.Ort;

                  KuSatz.Berichtadresse.Firma:=OldKuSatz.Berichtadresse.Firma;
                  KuSatz.Berichtadresse.Zusatz:=OldKuSatz.Berichtadresse.Zusatz;
                  KuSatz.Berichtadresse.Strasse:=OldKuSatz.Berichtadresse.Strasse;
                  KuSatz.Berichtadresse.LandKz:=OldKuSatz.Berichtadresse.LandKz;
                  KuSatz.Berichtadresse.Plz:=OldKuSatz.Berichtadresse.Plz;
                  KuSatz.Berichtadresse.Ort:=OldKuSatz.Berichtadresse.Ort;
                  for i:=1 to 10 do
                    begin
                      KuSatz.IsdnZugriff[i].IsdnNummer:=OldKuSatz.IsdnZugriff[i].IsdnNummer;
                      KuSatz.IsdnZugriff[i].AnsprechZ:=OldKuSatz.IsdnZugriff[i].AnsprechZ;
                    end;
                  for i:=1 to 10 do
                    begin
                      KuSatz.Ansprechpartner[i].Anrede:=OldKuSatz.Ansprechpartner[i].Anrede;
                      KuSatz.Ansprechpartner[i].Titel:=OldKuSatz.Ansprechpartner[i].Titel;
                      KuSatz.Ansprechpartner[i].Vorname:=OldKuSatz.Ansprechpartner[i].Vorname;
                      KuSatz.Ansprechpartner[i].Name:=OldKuSatz.Ansprechpartner[i].Name;
                      KuSatz.Ansprechpartner[i].Telefon:=OldKuSatz.Ansprechpartner[i].Telefon;
                      KuSatz.Ansprechpartner[i].Telefax:=OldKuSatz.Ansprechpartner[i].Telefax;
                      KuSatz.Ansprechpartner[i].Handy:=OldKuSatz.Ansprechpartner[i].Handy;
                      KuSatz.Ansprechpartner[i].eMail:=OldKuSatz.Ansprechpartner[i].eMail;
                      KuSatz.Ansprechpartner[i].Briefanrede:=OldKuSatz.Ansprechpartner[i].Briefanrede;
                      Stl:=TStringlist.Create;
                      GetStlFromBuffer(OldKuSatz.Ansprechpartner[i].Notiz,Sizeof(OldKuSatz.Ansprechpartner[i].Notiz),Stl);
                      SetStlToBuffer(KuSatz.Ansprechpartner[i].Notiz,Sizeof(KuSatz.Ansprechpartner[i].Notiz),Stl);
                      Stl.Free;
                    end;
                  KuSatz.Aenderungsdat:=OldKuSatz.Aenderungsdat;
                  KuSatz.Konto      :=OldKuSatz.Konto;
                  KuSatz.BLZ        :=OldKuSatz.BLZ;
                  KuSatz.Bankname   :=OldKuSatz.Bankname;
                  KuSatz.Formular   :=OldKuSatz.Formular;
                  KuSatz.Katalog    :=OldKuSatz.Katalog;
                  KuSatz.Brief      :=OldKuSatz.Brief;
                  KuSatz.Valoo      :=OldKuSatz.Valoo;
                  KuSatz.Version    :=OldKuSatz.Version;
                  KuSatz.BinKuLiNralt:=OldKuSatz.BinKuLiNralt;
                  KuSatz.PharmaFlag :=OldKuSatz.PharmaFlag;
                  KuSatz.Mailing1   :=OldKuSatz.Mailing1;
                  KuSatz.Mailing2   :=OldKuSatz.Mailing2;
                  KuSatz.MailDat1   :=OldKuSatz.MailDat1;
                  KuSatz.MailDat2   :=OldKuSatz.MailDat2;
                  KuSatz.Aktion     :=OldKuSatz.aktion;
                  Stl:=TStringlist.Create;
                  GetStlFromBuffer(OldKuSatz.Sonstiges,Sizeof(OldKuSatz.Sonstiges),Stl);
                  SetStlToBuffer(KuSatz.Sonstiges,Sizeof(KuSatz.Sonstiges),Stl);
                  GetStlFromBuffer(OldKuSatz.Notizen,Sizeof(OldKuSatz.Notizen),Stl);
                  SetStlToBuffer(KuSatz.Notizen,Sizeof(KuSatz.Notizen),Stl);
                  Stl.Free;

                  KuSatz.Sonderkz1  :=OldKuSatz.Sonderkz1;
                  KuSatz.Sonderkz2  :=OldKuSatz.Sonderkz2;
                  KuSatz.Sprache    :=OldKuSatz.Sprache;
                  KuSatz.Internet   :=OldKuSatz.Internet;
                  KuSatz.PreisKategorie :=OldKuSatz.PreisKategorie;
                  KuSatz.Sperrflag  :=OldKuSatz.Sperrflag;
                  KuSatz.Mwstkz     :=OldKuSatz.Mwstkz;
                  KuSatz.RabattProzent :=OldKuSatz.RabattProzent;
                  KuSatz.SkontoTage :=OldKuSatz.SkontoTage;
                  KuSatz.SkontoProzent :=OldKuSatz.SkontoProzent;
                  KuSatz.NettoTage  :=OldKuSatz.NettoTage;
                  KuSatz.Land       :=OldKuSatz.Land;
                  KuSatz.RgLand     :=OldKuSatz.RgLand;
                  KuSatz.BeLand     :=OldKuSatz.BeLand;
                  KuSatz.LiLand     :=OldKuSatz.LiLand;
                  KuSatz.UmstId     :=OldKuSatz.UmstId;

                  Stl:=TStringlist.Create;
                  GetStlFromBuffer(OldKuSatz.FaktuNotizen,Sizeof(OldKuSatz.FaktuNotizen),Stl);
                  SetStlToBuffer(KuSatz.FaktuNotizen,Sizeof(KuSatz.FaktuNotizen),Stl);
                  GetStlFromBuffer(OldKuSatz.PruefberichtNotizen,Sizeof(OldKuSatz.PruefberichtNotizen),Stl);
                  SetStlToBuffer(KuSatz.PruefberichtNotizen,Sizeof(KuSatz.PruefberichtNotizen),Stl);
                  GetStlFromBuffer(OldKuSatz.ProbeneingangNotizen,Sizeof(OldKuSatz.ProbeneingangNotizen),Stl);
                  SetStlToBuffer(KuSatz.ProbeneingangNotizen,Sizeof(KuSatz.ProbeneingangNotizen),Stl);
                  GetStlFromBuffer(OldKuSatz.BerichtPdfEmail,Sizeof(OldKuSatz.BerichtPdfEmail),Stl);
                  SetStlToBuffer(KuSatz.BerichtPdfEmail,Sizeof(KuSatz.BerichtPdfEmail),Stl);
                  Stl.Free;
                  KuSatz.BinKuLiNr  :=OldKuSatz.BinKuLiNr;
                  KuSatz.Zusatz2    :=OldKuSatz.Zusatz2;
                  KuSatz.Deaktiviert:=OldKuSatz.Deaktiviert;
                  KuSatz.PollenInfoDatum :=OldKuSatz.PollenInfoDatum;
                  KuSatz.PBstempeln :=OldKuSatz.PBstempeln;
                  KuSatz.KKuerzel    :=OldKuSatz.KKuerzel;
                  KuSatz.KStrasse    :=OldKuSatz.KStrasse;
                  KuSatz.PbPdfStattPi:=OldKuSatz.PbPdfStattPi;
                  KuSatz.UmstIdAltern :=OldKuSatz.UmstIdAltern;
                  KuSatz.LetztesAusgabeDatum :=OldKuSatz.LetztesAusgabeDatum;
                  KuSatz.Vermittler :=OldKuSatz.Vermittler; {}
            b:=false;
            Stl:=TStringlist.Create;
            GetStlFromBuffer(KuSatz.PaNotizen,Sizeof(KuSatz.PaNotizen),Stl);
            if Stl.Count=0
              then
                begin
                  GetStlFromBuffer(OldKuSatz.PaNotizen,Sizeof(OldKuSatz.PaNotizen),Stl);
                  SetStlToBuffer(KuSatz.PaNotizen,Sizeof(KuSatz.PaNotizen),Stl);
                  if Stl.Count>0 then b:=true;
                end
              else trace('Ku '+Stri(KuSatz.Nummer)+' enthält PA-Notizen');
            GetStlFromBuffer(KuSatz.FaktuNotizen2,Sizeof(KuSatz.FaktuNotizen2),Stl);
            if Stl.Count=0
              then
                begin
                  GetStlFromBuffer(OldKuSatz.FaktuNotizen2,Sizeof(OldKuSatz.FaktuNotizen2),Stl);
                  SetStlToBuffer(KuSatz.FaktuNotizen2,Sizeof(KuSatz.FaktuNotizen2),Stl);
                  if Stl.Count>0 then b:=true;
                end
              else trace('Ku '+Stri(KuSatz.Nummer)+' enthält Faktu-Notizen-2');
            Stl.Free;
            if b
              then
                begin
                  SaveKunde(sn,KuSatz);
                  z:=z+1;
                end;
          end;
    end;
  fs.Free;
  ZurInfo(Stri(z)+' Kunden aktualisiert.');
end;

procedure TMain.ImportvonLieferdaten1Click(Sender: TObject);
type OldKundenType = record
                  Nummer     : integer;
                  Kategorie  : integer;  // 0..99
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
                  Lieferadresse : record
                                      Firma      : char40;
                                      Zusatz     : char30;
                                      Strasse    : char30;
                                      LandKz     : char3;
                                      Plz        : char10;
                                      Ort        : char30;
                                  end;
                  Rechnungadresse : record
                                      Firma      : char40;
                                      Zusatz     : char30;
                                      Strasse    : char30;
                                      LandKz     : char3;
                                      Plz        : char10;
                                      Ort        : char30;
                                  end;
                  Berichtadresse : record
                                      Firma      : char40;
                                      Zusatz     : char30;
                                      Strasse    : char30;
                                      LandKz     : char3;
                                      Plz        : char10;
                                      Ort        : char30;
                                  end;
                  IsdnZugriff : array[1..10] of record
                                                  IsdnNummer : char20;
                                                  AnsprechZ  : byte; // 0=Haupt,1..10
                                              end;
                  Ansprechpartner : array [1..10] of record
                                                         Anrede  : char4;
                                                         Titel   : char30;
                                                         Vorname : char30;
                                                         Name    : char30;
                                                         Telefon : char20;
                                                         Telefax : char20;
                                                         Handy   : char20;
                                                         eMail   : char40;
                                                         Briefanrede : char40;
                                                         Notiz : array [1..266] of char;
                                                     end;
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
                  Sonstiges  : array [1..100] of byte;
                  Notizen    : array [1..200] of char;
                  Sonderkz1  : integer;  // 1:k.B. statt n.n.
                  Sonderkz2  : integer;  // 1:keine Ergebnis-Darstellung
                  Sprache    : byte;     // 0=deutsch, 1=englisch
                  Internet   : char60;
                  PreisKategorie : byte;  // 1-10
                  Sperrflag  : byte;  // 0=offen, 1=gesperrt, 2=noch kein Kunde
                  Mwstkz     : byte;  // 0=ohne, 1=mit MWSt
                  RabattProzent : byte;
                  SkontoTage : word;
                  SkontoProzent : word;
                  NettoTage  : word;
                  Land       : char20;
                  RgLand     : char20;
                  BeLand     : char20;
                  LiLand     : char20;
                  UmstId     : char20;
                  FaktuNotizen : array [1..400] of char;
                  PruefberichtNotizen : array [1..400] of char;
                  ProbeneingangNotizen : array [1..800] of char; // 800Bytes ab 6.7.04
                  BinKuLiNr  : char16;
                  Zusatz2    : char40;
                  Deaktiviert: byte;    // ab 14.11.2005 Wunsch von Antje
                  PollenInfoDatum : TTag; // ab 11.07.2006
                  PBstempeln : byte;      // ab 19.07.2006 Fr. Richards
                  KKuerzel    : char30;   // ab 04.11.06 bei Kunden
                  KStrasse    : char40;
                  BerichtPdfEmail : array [1..400] of char;
                  PbPdfStattPi: byte;    // ab 12.03.08
                  UmstIdAltern : char40; // ab 02.09.08
                  LetztesAusgabeDatum : TTag;
                  Vermittler : integer;  // ab 12.04.2010
                  Reserve    : array [8674..10000] of byte;
                end;
var i,z,control : integer;
    OldKuSatz : OldKundenType;
    KuSatz : KundenType;
    fs : TFilestream;
    Stl : TStringlist;
begin
  WinClr('Lieferanten einlesen');
  WinSet('Achtung!');
  WinSet('Die bisher vorhandenen Lieferanten gehen dabei verloren!');
  WinSet('Sind Sie sicher ?');
  WinShowIcon(3,3,control);
  if control<>0 then exit;
  try
  fs:=TFilestream.Create(NormDirVz+'OLDLIEFER.DES',fmOpenRead or fmShareDenyNone);
  except
   ZurInfo('Die Datei OLDLIEFER.DES existiert nicht.');
   exit;
  end;
  fTruncate(fLiefer,1);
  Clear(KuSatz,Sizeof(KuSatz));
  z:=0;
  while fs.Position<fs.Size do
    begin
      fs.Read(OldKuSatz,Sizeof(OldKuSatz));
      Clear(KuSatz,Sizeof(KuSatz));
      KuSatz.Nummer:=OldKuSatz.Nummer;
      KuSatz.Kategorie_:=OldKuSatz.Kategorie;
                  KuSatz.LKuerzel   :=OldKuSatz.LKuerzel;
                  KuSatz.Firma      :=OldKuSatz.Firma;
                  KuSatz.Zusatz1    :=OldKuSatz.Zusatz1;
                  KuSatz.LStrasse   :=OldKuSatz.LStrasse;
                  KuSatz.LandKz     :=OldKuSatz.LandKz;
                  KuSatz.Plz        :=OldKuSatz.Plz;
                  KuSatz.Ort        :=OldKuSatz.Ort;
                  KuSatz.Postfach   :=OldKuSatz.Postfach;
                  KuSatz.PostfachPlz:=OldKuSatz.PostfachPlz;
                  KuSatz.Telefon    :=OldKuSatz.Telefon;
                  KuSatz.Telefax    :=OldKuSatz.Telefax;
                  KuSatz.eMail      :=OldKuSatz.eMail;
                  KuSatz.Lieferadresse.Firma:=OldKuSatz.Lieferadresse.Firma;
                  KuSatz.Lieferadresse.Zusatz:=OldKuSatz.Lieferadresse.Zusatz;
                  KuSatz.Lieferadresse.Strasse:=OldKuSatz.Lieferadresse.Strasse;
                  KuSatz.Lieferadresse.LandKz:=OldKuSatz.Lieferadresse.LandKz;
                  KuSatz.Lieferadresse.Plz:=OldKuSatz.Lieferadresse.Plz;
                  KuSatz.Lieferadresse.Ort:=OldKuSatz.Lieferadresse.Ort;

                  KuSatz.Rechnungadresse.Firma:=OldKuSatz.Rechnungadresse.Firma;
                  KuSatz.Rechnungadresse.Zusatz:=OldKuSatz.Rechnungadresse.Zusatz;
                  KuSatz.Rechnungadresse.Strasse:=OldKuSatz.Rechnungadresse.Strasse;
                  KuSatz.Rechnungadresse.LandKz:=OldKuSatz.Rechnungadresse.LandKz;
                  KuSatz.Rechnungadresse.Plz:=OldKuSatz.Rechnungadresse.Plz;
                  KuSatz.Rechnungadresse.Ort:=OldKuSatz.Rechnungadresse.Ort;

                  KuSatz.Berichtadresse.Firma:=OldKuSatz.Berichtadresse.Firma;
                  KuSatz.Berichtadresse.Zusatz:=OldKuSatz.Berichtadresse.Zusatz;
                  KuSatz.Berichtadresse.Strasse:=OldKuSatz.Berichtadresse.Strasse;
                  KuSatz.Berichtadresse.LandKz:=OldKuSatz.Berichtadresse.LandKz;
                  KuSatz.Berichtadresse.Plz:=OldKuSatz.Berichtadresse.Plz;
                  KuSatz.Berichtadresse.Ort:=OldKuSatz.Berichtadresse.Ort;
//MD 24.09.2012 Beginn
                  clear(Kusatz.Felder_geaendert, SizeOf(Kusatz.Felder_geaendert));
{                  for i:=1 to 10 do
                    begin
                      KuSatz.IsdnZugriff[i].IsdnNummer:=OldKuSatz.IsdnZugriff[i].IsdnNummer;
                      KuSatz.IsdnZugriff[i].AnsprechZ:=OldKuSatz.IsdnZugriff[i].AnsprechZ;
                    end;
}
//MD 24.09.2012 Ende
                  for i:=1 to 10 do
                    begin
                      KuSatz.Ansprechpartner[i].Anrede:=OldKuSatz.Ansprechpartner[i].Anrede;
                      KuSatz.Ansprechpartner[i].Titel:=OldKuSatz.Ansprechpartner[i].Titel;
                      KuSatz.Ansprechpartner[i].Vorname:=OldKuSatz.Ansprechpartner[i].Vorname;
                      KuSatz.Ansprechpartner[i].Name:=OldKuSatz.Ansprechpartner[i].Name;
                      KuSatz.Ansprechpartner[i].Telefon:=OldKuSatz.Ansprechpartner[i].Telefon;
                      KuSatz.Ansprechpartner[i].Telefax:=OldKuSatz.Ansprechpartner[i].Telefax;
                      KuSatz.Ansprechpartner[i].Handy:=OldKuSatz.Ansprechpartner[i].Handy;
                      KuSatz.Ansprechpartner[i].eMail:=OldKuSatz.Ansprechpartner[i].eMail;
                      KuSatz.Ansprechpartner[i].Briefanrede:=OldKuSatz.Ansprechpartner[i].Briefanrede;
                      Stl:=TStringlist.Create;
                      GetStlFromBuffer(OldKuSatz.Ansprechpartner[i].Notiz,Sizeof(OldKuSatz.Ansprechpartner[i].Notiz),Stl);
                      SetStlToBuffer(KuSatz.Ansprechpartner[i].Notiz,Sizeof(KuSatz.Ansprechpartner[i].Notiz),Stl);
                      Stl.Free;
                    end;
                  KuSatz.Aenderungsdat:=OldKuSatz.Aenderungsdat;
                  KuSatz.Konto      :=OldKuSatz.Konto;
                  KuSatz.BLZ        :=OldKuSatz.BLZ;
                  KuSatz.Bankname   :=OldKuSatz.Bankname;
                  KuSatz.Formular   :=OldKuSatz.Formular;
                  KuSatz.Katalog    :=OldKuSatz.Katalog;
                  KuSatz.Brief      :=OldKuSatz.Brief;
                  KuSatz.Valoo      :=OldKuSatz.Valoo;
                  KuSatz.Version    :=OldKuSatz.Version;
                  KuSatz.BinKuLiNralt:=OldKuSatz.BinKuLiNralt;
                  KuSatz.PharmaFlag :=OldKuSatz.PharmaFlag;
                  KuSatz.Mailing1   :=OldKuSatz.Mailing1;
                  KuSatz.Mailing2   :=OldKuSatz.Mailing2;
                  KuSatz.MailDat1   :=OldKuSatz.MailDat1;
                  KuSatz.MailDat2   :=OldKuSatz.MailDat2;
                  KuSatz.Aktion     :=OldKuSatz.aktion;
                  Stl:=TStringlist.Create;
                  GetStlFromBuffer(OldKuSatz.Sonstiges,Sizeof(OldKuSatz.Sonstiges),Stl);
                  SetStlToBuffer(KuSatz.Sonstiges,Sizeof(KuSatz.Sonstiges),Stl);
                  GetStlFromBuffer(OldKuSatz.Notizen,Sizeof(OldKuSatz.Notizen),Stl);
                  SetStlToBuffer(KuSatz.Notizen,Sizeof(KuSatz.Notizen),Stl);
                  Stl.Free;

                  KuSatz.Sonderkz1  :=OldKuSatz.Sonderkz1;
                  KuSatz.Sonderkz2  :=OldKuSatz.Sonderkz2;
                  KuSatz.Sprache    :=OldKuSatz.Sprache;
                  KuSatz.Internet   :=OldKuSatz.Internet;
                  KuSatz.PreisKategorie :=OldKuSatz.PreisKategorie;
                  KuSatz.Sperrflag  :=OldKuSatz.Sperrflag;
                  KuSatz.Mwstkz     :=OldKuSatz.Mwstkz;
                  KuSatz.RabattProzent_Neu :=OldKuSatz.RabattProzent;
                  KuSatz.SkontoTage :=OldKuSatz.SkontoTage;
                  KuSatz.SkontoProzent :=OldKuSatz.SkontoProzent;
                  KuSatz.NettoTage  :=OldKuSatz.NettoTage;
                  //KuSatz.Land       :=OldKuSatz.Land;
                  KuSatz.RgLand     :=OldKuSatz.RgLand;
                  KuSatz.BeLand     :=OldKuSatz.BeLand;
                  KuSatz.LiLand     :=OldKuSatz.LiLand;
                  KuSatz.UmstId     :=OldKuSatz.UmstId;

                  Stl:=TStringlist.Create;
                  GetStlFromBuffer(OldKuSatz.FaktuNotizen,Sizeof(OldKuSatz.FaktuNotizen),Stl);
                  SetStlToBuffer(KuSatz.FaktuNotizen,Sizeof(KuSatz.FaktuNotizen),Stl);
                  GetStlFromBuffer(OldKuSatz.PruefberichtNotizen,Sizeof(OldKuSatz.PruefberichtNotizen),Stl);
                  SetStlToBuffer(KuSatz.PruefberichtNotizen,Sizeof(KuSatz.PruefberichtNotizen),Stl);
                  GetStlFromBuffer(OldKuSatz.ProbeneingangNotizen,Sizeof(OldKuSatz.ProbeneingangNotizen),Stl);
                  SetStlToBuffer(KuSatz.ProbeneingangNotizen,Sizeof(KuSatz.ProbeneingangNotizen),Stl);
                  GetStlFromBuffer(OldKuSatz.BerichtPdfEmail,Sizeof(OldKuSatz.BerichtPdfEmail),Stl);
                  SetStlToBuffer(KuSatz.BerichtPdfEmail,Sizeof(KuSatz.BerichtPdfEmail),Stl);
                  Stl.Free;
                  KuSatz.BinKuLiNr  :=OldKuSatz.BinKuLiNr;
                  KuSatz.Zusatz2    :=OldKuSatz.Zusatz2;
                  KuSatz.Deaktiviert:=OldKuSatz.Deaktiviert;
                  KuSatz.PollenInfoDatum :=OldKuSatz.PollenInfoDatum;
                  KuSatz.PBstempeln :=OldKuSatz.PBstempeln;
                  KuSatz.KKuerzel    :=OldKuSatz.KKuerzel;
                  KuSatz.KStrasse    :=OldKuSatz.KStrasse;
                  KuSatz.PbPdfStattPi:=OldKuSatz.PbPdfStattPi;
                  KuSatz.UmstIdAltern :=OldKuSatz.UmstIdAltern;
                  KuSatz.LetztesAusgabeDatum :=OldKuSatz.LetztesAusgabeDatum;
                  KuSatz.Vermittler :=OldKuSatz.Vermittler;

      if KuSatz.Nummer>0
        then begin fWrite(fLiefer,KuSatz); z:=z+1; end;
    end;
  fs.Free;
  ZurInfo(Stri(z)+' Lieferanten übernommen.');
end;

procedure TMain.SprachenDebugFlag1Click(Sender: TObject);
begin
  SprachenDebugFlag:=not(SprachenDebugFlag);
end;

procedure TMain.ImportvonAdressdaten1Click(Sender: TObject);
type OldKundenType = record
                  Nummer     : integer;
                  Kategorie  : integer;  // 0..99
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
                  Lieferadresse : record
                                      Firma      : char40;
                                      Zusatz     : char30;
                                      Strasse    : char30;
                                      LandKz     : char3;
                                      Plz        : char10;
                                      Ort        : char30;
                                  end;
                  Rechnungadresse : record
                                      Firma      : char40;
                                      Zusatz     : char30;
                                      Strasse    : char30;
                                      LandKz     : char3;
                                      Plz        : char10;
                                      Ort        : char30;
                                  end;
                  Berichtadresse : record
                                      Firma      : char40;
                                      Zusatz     : char30;
                                      Strasse    : char30;
                                      LandKz     : char3;
                                      Plz        : char10;
                                      Ort        : char30;
                                  end;
                  IsdnZugriff : array[1..10] of record
                                                  IsdnNummer : char20;
                                                  AnsprechZ  : byte; // 0=Haupt,1..10
                                              end;
                  Ansprechpartner : array [1..10] of record
                                                         Anrede  : char4;
                                                         Titel   : char30;
                                                         Vorname : char30;
                                                         Name    : char30;
                                                         Telefon : char20;
                                                         Telefax : char20;
                                                         Handy   : char20;
                                                         eMail   : char40;
                                                         Briefanrede : char40;
                                                         Notiz : array [1..266] of char;
                                                     end;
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
                  Sonstiges  : array [1..100] of byte;
                  Notizen    : array [1..200] of char;
                  Sonderkz1  : integer;  // 1:k.B. statt n.n.
                  Sonderkz2  : integer;  // 1:keine Ergebnis-Darstellung
                  Sprache    : byte;     // 0=deutsch, 1=englisch
                  Internet   : char60;
                  PreisKategorie : byte;  // 1-10
                  Sperrflag  : byte;  // 0=offen, 1=gesperrt, 2=noch kein Kunde
                  Mwstkz     : byte;  // 0=ohne, 1=mit MWSt
                  RabattProzent : byte;
                  SkontoTage : word;
                  SkontoProzent : word;
                  NettoTage  : word;
                  Land       : char20;
                  RgLand     : char20;
                  BeLand     : char20;
                  LiLand     : char20;
                  UmstId     : char20;
                  FaktuNotizen : array [1..400] of char;
                  PruefberichtNotizen : array [1..400] of char;
                  ProbeneingangNotizen : array [1..800] of char; // 800Bytes ab 6.7.04
                  BinKuLiNr  : char16;
                  Zusatz2    : char40;
                  Deaktiviert: byte;    // ab 14.11.2005 Wunsch von Antje
                  PollenInfoDatum : TTag; // ab 11.07.2006
                  PBstempeln : byte;      // ab 19.07.2006 Fr. Richards
                  KKuerzel    : char30;   // ab 04.11.06 bei Kunden
                  KStrasse    : char40;
                  BerichtPdfEmail : array [1..400] of char;
                  PbPdfStattPi: byte;    // ab 12.03.08
                  UmstIdAltern : char40; // ab 02.09.08
                  LetztesAusgabeDatum : TTag;
                  Vermittler : integer;  // ab 12.04.2010
                  Reserve    : array [8674..10000] of byte;
                end;
var i,z,control : integer;
    OldKuSatz : OldKundenType;
    KuSatz : KundenType;
    fs : TFilestream;
    Stl : TStringlist;
begin
  WinClr('Adressdaten einlesen');
  WinSet('Achtung!');
  WinSet('Die bisher vorhandenen Adressdaten gehen dabei verloren!');
  WinSet('Sind Sie sicher ?');
  WinShowIcon(3,3,control);
  if control<>0 then exit;
  try
  fs:=TFilestream.Create(NormDirVz+'OLDADRESS.DES',fmOpenRead or fmShareDenyNone);
  except
   ZurInfo('Die Datei OLDADRESS.DES existiert nicht.');
   exit;
  end;
  fTruncate(fAdress,1);
  Clear(KuSatz,Sizeof(KuSatz));
  z:=0;
  while fs.Position<fs.Size do
    begin
      fs.Read(OldKuSatz,Sizeof(OldKuSatz));
      Clear(KuSatz,Sizeof(KuSatz));
      KuSatz.Nummer:=OldKuSatz.Nummer;
      KuSatz.Kategorie_:=OldKuSatz.Kategorie;
                  KuSatz.LKuerzel   :=OldKuSatz.LKuerzel;
                  KuSatz.Firma      :=OldKuSatz.Firma;
                  KuSatz.Zusatz1    :=OldKuSatz.Zusatz1;
                  KuSatz.LStrasse   :=OldKuSatz.LStrasse;
                  KuSatz.LandKz     :=OldKuSatz.LandKz;
                  KuSatz.Plz        :=OldKuSatz.Plz;
                  KuSatz.Ort        :=OldKuSatz.Ort;
                  KuSatz.Postfach   :=OldKuSatz.Postfach;
                  KuSatz.PostfachPlz:=OldKuSatz.PostfachPlz;
                  KuSatz.Telefon    :=OldKuSatz.Telefon;
                  KuSatz.Telefax    :=OldKuSatz.Telefax;
                  KuSatz.eMail      :=OldKuSatz.eMail;
                  KuSatz.Lieferadresse.Firma:=OldKuSatz.Lieferadresse.Firma;
                  KuSatz.Lieferadresse.Zusatz:=OldKuSatz.Lieferadresse.Zusatz;
                  KuSatz.Lieferadresse.Strasse:=OldKuSatz.Lieferadresse.Strasse;
                  KuSatz.Lieferadresse.LandKz:=OldKuSatz.Lieferadresse.LandKz;
                  KuSatz.Lieferadresse.Plz:=OldKuSatz.Lieferadresse.Plz;
                  KuSatz.Lieferadresse.Ort:=OldKuSatz.Lieferadresse.Ort;

                  KuSatz.Rechnungadresse.Firma:=OldKuSatz.Rechnungadresse.Firma;
                  KuSatz.Rechnungadresse.Zusatz:=OldKuSatz.Rechnungadresse.Zusatz;
                  KuSatz.Rechnungadresse.Strasse:=OldKuSatz.Rechnungadresse.Strasse;
                  KuSatz.Rechnungadresse.LandKz:=OldKuSatz.Rechnungadresse.LandKz;
                  KuSatz.Rechnungadresse.Plz:=OldKuSatz.Rechnungadresse.Plz;
                  KuSatz.Rechnungadresse.Ort:=OldKuSatz.Rechnungadresse.Ort;

                  KuSatz.Berichtadresse.Firma:=OldKuSatz.Berichtadresse.Firma;
                  KuSatz.Berichtadresse.Zusatz:=OldKuSatz.Berichtadresse.Zusatz;
                  KuSatz.Berichtadresse.Strasse:=OldKuSatz.Berichtadresse.Strasse;
                  KuSatz.Berichtadresse.LandKz:=OldKuSatz.Berichtadresse.LandKz;
                  KuSatz.Berichtadresse.Plz:=OldKuSatz.Berichtadresse.Plz;
                  KuSatz.Berichtadresse.Ort:=OldKuSatz.Berichtadresse.Ort;
//MD 24.09.2012 beginn
                  clear(Kusatz.Felder_geaendert, SizeOf(Kusatz.Felder_geaendert));
{                  for i:=1 to 10 do
                    begin
                      KuSatz.IsdnZugriff[i].IsdnNummer:=OldKuSatz.IsdnZugriff[i].IsdnNummer;
                      KuSatz.IsdnZugriff[i].AnsprechZ:=OldKuSatz.IsdnZugriff[i].AnsprechZ;
                    end;
}
//MD 24.09.2012 Ende
                  for i:=1 to 10 do
                    begin
                      KuSatz.Ansprechpartner[i].Anrede:=OldKuSatz.Ansprechpartner[i].Anrede;
                      KuSatz.Ansprechpartner[i].Titel:=OldKuSatz.Ansprechpartner[i].Titel;
                      KuSatz.Ansprechpartner[i].Vorname:=OldKuSatz.Ansprechpartner[i].Vorname;
                      KuSatz.Ansprechpartner[i].Name:=OldKuSatz.Ansprechpartner[i].Name;
                      KuSatz.Ansprechpartner[i].Telefon:=OldKuSatz.Ansprechpartner[i].Telefon;
                      KuSatz.Ansprechpartner[i].Telefax:=OldKuSatz.Ansprechpartner[i].Telefax;
                      KuSatz.Ansprechpartner[i].Handy:=OldKuSatz.Ansprechpartner[i].Handy;
                      KuSatz.Ansprechpartner[i].eMail:=OldKuSatz.Ansprechpartner[i].eMail;
                      KuSatz.Ansprechpartner[i].Briefanrede:=OldKuSatz.Ansprechpartner[i].Briefanrede;
                      Stl:=TStringlist.Create;
                      GetStlFromBuffer(OldKuSatz.Ansprechpartner[i].Notiz,Sizeof(OldKuSatz.Ansprechpartner[i].Notiz),Stl);
                      SetStlToBuffer(KuSatz.Ansprechpartner[i].Notiz,Sizeof(KuSatz.Ansprechpartner[i].Notiz),Stl);
                      Stl.Free;
                    end;
                  KuSatz.Aenderungsdat:=OldKuSatz.Aenderungsdat;
                  KuSatz.Konto      :=OldKuSatz.Konto;
                  KuSatz.BLZ        :=OldKuSatz.BLZ;
                  KuSatz.Bankname   :=OldKuSatz.Bankname;
                  KuSatz.Formular   :=OldKuSatz.Formular;
                  KuSatz.Katalog    :=OldKuSatz.Katalog;
                  KuSatz.Brief      :=OldKuSatz.Brief;
                  KuSatz.Valoo      :=OldKuSatz.Valoo;
                  KuSatz.Version    :=OldKuSatz.Version;
                  KuSatz.BinKuLiNralt:=OldKuSatz.BinKuLiNralt;
                  KuSatz.PharmaFlag :=OldKuSatz.PharmaFlag;
                  KuSatz.Mailing1   :=OldKuSatz.Mailing1;
                  KuSatz.Mailing2   :=OldKuSatz.Mailing2;
                  KuSatz.MailDat1   :=OldKuSatz.MailDat1;
                  KuSatz.MailDat2   :=OldKuSatz.MailDat2;
                  KuSatz.Aktion     :=OldKuSatz.aktion;
                  Stl:=TStringlist.Create;
                  GetStlFromBuffer(OldKuSatz.Sonstiges,Sizeof(OldKuSatz.Sonstiges),Stl);
                  SetStlToBuffer(KuSatz.Sonstiges,Sizeof(KuSatz.Sonstiges),Stl);
                  GetStlFromBuffer(OldKuSatz.Notizen,Sizeof(OldKuSatz.Notizen),Stl);
                  SetStlToBuffer(KuSatz.Notizen,Sizeof(KuSatz.Notizen),Stl);
                  Stl.Free;

                  KuSatz.Sonderkz1  :=OldKuSatz.Sonderkz1;
                  KuSatz.Sonderkz2  :=OldKuSatz.Sonderkz2;
                  KuSatz.Sprache    :=OldKuSatz.Sprache;
                  KuSatz.Internet   :=OldKuSatz.Internet;
                  KuSatz.PreisKategorie :=OldKuSatz.PreisKategorie;
                  KuSatz.Sperrflag  :=OldKuSatz.Sperrflag;
                  KuSatz.Mwstkz     :=OldKuSatz.Mwstkz;
                  KuSatz.RabattProzent_Neu :=OldKuSatz.RabattProzent;
                  KuSatz.SkontoTage :=OldKuSatz.SkontoTage;
                  KuSatz.SkontoProzent :=OldKuSatz.SkontoProzent;
                  KuSatz.NettoTage  :=OldKuSatz.NettoTage;
                  //KuSatz.Land       :=OldKuSatz.Land;
                  KuSatz.RgLand     :=OldKuSatz.RgLand;
                  KuSatz.BeLand     :=OldKuSatz.BeLand;
                  KuSatz.LiLand     :=OldKuSatz.LiLand;
                  KuSatz.UmstId     :=OldKuSatz.UmstId;

                  Stl:=TStringlist.Create;
                  GetStlFromBuffer(OldKuSatz.FaktuNotizen,Sizeof(OldKuSatz.FaktuNotizen),Stl);
                  SetStlToBuffer(KuSatz.FaktuNotizen,Sizeof(KuSatz.FaktuNotizen),Stl);
                  GetStlFromBuffer(OldKuSatz.PruefberichtNotizen,Sizeof(OldKuSatz.PruefberichtNotizen),Stl);
                  SetStlToBuffer(KuSatz.PruefberichtNotizen,Sizeof(KuSatz.PruefberichtNotizen),Stl);
                  GetStlFromBuffer(OldKuSatz.ProbeneingangNotizen,Sizeof(OldKuSatz.ProbeneingangNotizen),Stl);
                  SetStlToBuffer(KuSatz.ProbeneingangNotizen,Sizeof(KuSatz.ProbeneingangNotizen),Stl);
                  GetStlFromBuffer(OldKuSatz.BerichtPdfEmail,Sizeof(OldKuSatz.BerichtPdfEmail),Stl);
                  SetStlToBuffer(KuSatz.BerichtPdfEmail,Sizeof(KuSatz.BerichtPdfEmail),Stl);
                  Stl.Free;
                  KuSatz.BinKuLiNr  :=OldKuSatz.BinKuLiNr;
                  KuSatz.Zusatz2    :=OldKuSatz.Zusatz2;
                  KuSatz.Deaktiviert:=OldKuSatz.Deaktiviert;
                  KuSatz.PollenInfoDatum :=OldKuSatz.PollenInfoDatum;
                  KuSatz.PBstempeln :=OldKuSatz.PBstempeln;
                  KuSatz.KKuerzel    :=OldKuSatz.KKuerzel;
                  KuSatz.KStrasse    :=OldKuSatz.KStrasse;
                  KuSatz.PbPdfStattPi:=OldKuSatz.PbPdfStattPi;
                  KuSatz.UmstIdAltern :=OldKuSatz.UmstIdAltern;
                  KuSatz.LetztesAusgabeDatum :=OldKuSatz.LetztesAusgabeDatum;
                  KuSatz.Vermittler :=OldKuSatz.Vermittler;

      if KuSatz.Nummer>0
        then begin fWrite(fAdress,KuSatz); z:=z+1; end;
    end;
  fs.Free;
  ZurInfo(Stri(z)+' Adressen übernommen.');
end;

procedure TMain.ImportvonErgebnistexten1Click(Sender: TObject);
var z,control : integer;
    OldSatz : ErgebnisType;
    ErgSatz : ErgebnisType;
    fs : TFilestream;
begin
  WinClr('Ergebnistexte einlesen');
  WinSet('Achtung!');
  WinSet('Die bisher vorhandenen Ergebnistexte gehen dabei verloren!');
  WinSet('Sind Sie sicher ?');
  WinShowIcon(3,3,control);
  if control<>0 then exit;
  try
  fs:=TFilestream.Create(NormDirVz+'OLDERGEBNIS.DES',fmOpenRead or fmShareDenyNone);
  except
   ZurInfo('Die Datei OLDERGEBNIS.DES existiert nicht.');
   exit;
  end;
  fTruncate(fErgebnis,1);
  fs.Position:=Sizeof(OldSatz);
  //Clear(ErgSatz,Sizeof(ErgSatz));
  z:=0;
  while fs.Position<fs.Size do
    begin
      fs.Read(OldSatz,Sizeof(OldSatz));
      //Clear(ErgSatz,Sizeof(ErgSatz));
      ErgSatz:=OldSatz;
      fWrite(fErgebnis,ErgSatz);
      if ErgSatz.Nummer>0
        then z:=z+1;
    end;
  fs.Free;
  ZurInfo(Stri(z)+' Ergebnistexte übernommen.');
end;

procedure TMain.ImportvonzustzlErgebnistexten1Click(Sender: TObject);
var z,control : integer;
    OldSatz : ErgTextType;
    ErgSatz : ErgTextType;
    fs : TFilestream;
begin
  WinClr('Ergebnistexte einlesen');
  WinSet('Achtung!');
  WinSet('Die bisher vorhandenen Ergebnistexte gehen dabei verloren!');
  WinSet('Sind Sie sicher ?');
  WinShowIcon(3,3,control);
  if control<>0 then exit;
  try
  fs:=TFilestream.Create(NormDirVz+'OLDERGTEXT.DES',fmOpenRead or fmShareDenyNone);
  except
   ZurInfo('Die Datei OLDERGTEXT.DES existiert nicht.');
   exit;
  end;
  fTruncate(fErgebnistext,1);
  fs.Position:=Sizeof(OldSatz);
  z:=0;
  while fs.Position<fs.Size do
    begin
      fs.Read(OldSatz,Sizeof(OldSatz));
      ErgSatz:=OldSatz;
      fWrite(fErgebnistext,ErgSatz);
      if ErgSatz.Nummer>0
        then z:=z+1;
    end;
  fs.Free;
  ZurInfo(Stri(z)+' zusätzliche Ergebnistexte übernommen.');
end;

procedure TMain.Inhalt1Click(Sender: TObject);
begin
  TAuftragposten.ShowAuftragPostenEx;
end;

procedure TMain.InhaltderProbendatei1Click(Sender: TObject);
var i,j,sn,fp,fp2 : integer;
    mj : TMonatJahr;
    c8 : record nr,Nextplace: integer; end;
    PiSatz : ProbenType;
    PbSatz : PruefType;
    Drucker : TDru;
begin
  mj:=GetMonatJahr(InputBox('Inhalt der Probendatei','Welcher Monat (0=aktuell) ?',''));
  if mj>0 then if ArchivExists(mj)=false then begin ZurInfo('Archiv ex. nicht'); exit; end;
  if mj>0
    then begin OpenArchiv(mj); fp:=fArProben; fp2:=fArPruef; end
    else begin fp:=fProben; fp2:=fPruef; end;
  Drucker:=TDru.Create();
  Drucker.Reset(0);
  Drucker.Titel:='Inhalt Probe.des';
  with Drucker do
    begin
      for sn:=0 to fFilesize(fp)-1 do
        begin
          fSeek(fp,sn);
          fRead(fp,PiSatz);
          //LoadProbe(sn,PiSatz);
          if (PrintNr=0) or (PrintNr>68)
            then
              begin
                if PrintNr>0 then PrintNewpage;
                StartPage(2,0,0);
                PrintStand('Inhalt der Probendatei');
                if mj>0
                  then PrintLine('Monat '+GiveMonatStr(mj))
                  else Printline('laufende Proben');
                PrintNewline;
                SetSchrift(38,0,0,'');
                PrintXY(1,-1,'lfd');
                PrintXY(8,-1,'PI-Nummer');
                PrintXYR(25,-1,'Ku-Nr');
                PrintXY(28,-1,'Kopie');
                PrintXY(36,-1,'Abschluss');
                PrintXY(47,-1,'Ges-Erg');
                PrintXY(55,-1,'Vorläufig');
                PrintXYR(72,-1,'Anz.PB');
                PrintNewline;
              end;
          Move(PiSatz,i,4);
          if i=0
            then
              begin
                PrintXY(1,-1,Stri(sn));
                PrintXY(10,-1,'leer, next='+Stri(PiSatz.KundenNummer0));
                PrintNewline;
              end
            else
              begin
                PrintXY(1,-1,Stri(sn));
                PrintXY(8,-1,GetPiKey(PiSatz.PIDat,PiSatz.PiLfd));
                PrintXYR(25,-1,Stri(PiSatz.KundenNummer0));
                PrintXY(30,-1,Stri(PiSatz.KopieNr));
                PrintXY(39,-1,Stri(PiSatz.Abgeschlossen));
                PrintXY(50,-1,Stri(PiSatz.Gesamtergebnis));
                PrintXY(59,-1,Stri(PiSatz.VorlaeufigKz));
                j:=0;
                for i:=1 to MaxPruefAuftrag do
                  if PISatz.PruefAuftrag[i].Art>0 then j:=j+1;
                PrintXYR(70,-1,Stri(j));

                PrintNewline;
              end;
        end;
      if PrintNr>0 then PrintNewpage;
      for sn:=0 to fFilesize(fp2)-1 do
        begin
          fSeek(fp2,sn);
          fRead(fp2,PbSatz);
          if (PrintNr=0) or (PrintNr>68)
            then
              begin
                if PrintNr>0 then PrintNewpage;
                StartPage(2,0,0);
                PrintStand('Inhalt der Prüfdatendatei');
                if mj>0
                  then PrintLine('Monat '+GiveMonatStr(mj))
                  else Printline('laufende Proben');
                PrintNewline;
                SetSchrift(38,0,0,'');
                PrintXY(1,-1,'lfd');
                PrintXY(8,-1,'PI-Nummer, lfd-Nr');
                PrintXY(27,-1,'PB-Nummer, Kopie');
                PrintXY(45,-1,'PA-Nr');
                PrintXY(54,-1,'Analyseart');
                PrintXY(65,-1,'Status');
                PrintXY(74,-1,'Ges-Erg');
                PrintNewline;
              end;
          Move(PbSatz,i,4);
          if i=0
            then
              begin
                PrintXY(1,-1,Stri(sn));
                Move(PbSatz,c8,8);
                PrintXY(10,-1,'leer, next='+Stri(c8.Nextplace));
                PrintNewline;
              end
            else
              begin
                PrintXY(1,-1,Stri(sn));
                PrintXY(8,-1,GetPiKey(PbSatz.PIDat,PbSatz.PiLfd)+'-'+Stri(PbSatz.ULfd));
                PrintXY(27,-1,GetPiKey(PbSatz.PbDat,PbSatz.PbLfd)+'  ('+Stri(PbSatz.PbKorrNr)+')');
                PrintXY(45,-1,Stri(PbSatz.PaNr));
                PrintXY(54,-1,Stri(PbSatz.Analyseart));
                PrintXY(67,-1,Stri(PbSatz.Status));
                PrintXY(77,-1,Stri(PbSatz.Gesamtergebnis));
                PrintNewline;
              end;
        end;
      if PrintNr>0 then PrintNewpage;
    end;
  Drucker.Preview;
  Drucker.Free;
end;

procedure TMain.ImportvonPaketpreisen1Click(Sender: TObject);
var z,control : integer;
    OldSatz : PaketType;
    ErgSatz : PaketType;
    fs : TFilestream;
begin
  WinClr('Paketpreise einlesen');
  WinSet('Achtung!');
  WinSet('Die bisher vorhandenen Paketpreise gehen dabei verloren!');
  WinSet('Sind Sie sicher ?');
  WinShowIcon(3,3,control);
  if control<>0 then exit;
  try
  fs:=TFilestream.Create(NormDirVz+'OLDPAKET.DES',fmOpenRead or fmShareDenyNone);
  except
   ZurInfo('Die Datei OLDPAKET.DES existiert nicht.');
   exit;
  end;
  fTruncate(fPaket,1);
  fs.Position:=Sizeof(OldSatz);
  //Clear(ErgSatz,Sizeof(ErgSatz));
  z:=0;
  while fs.Position<fs.Size do
    begin
      fs.Read(OldSatz,Sizeof(OldSatz));
      //Clear(ErgSatz,Sizeof(ErgSatz));
      ErgSatz:=OldSatz;
      fWrite(fPaket,ErgSatz);
      if ErgSatz.Nummer>0
        then z:=z+1;
    end;
  fs.Free;
  ZurInfo(Stri(z)+' Paketpreise übernommen.');
end;

procedure TMain.InhaltSchlsselverzeichnis1Click(Sender: TObject);
var sn : integer;
    st,sh : astring;
    found : boolean;
    mj : TMonatJahr;
    Drucker : TDru;
    procedure NewKopf;
    begin
      with Drucker do
        begin
                if PrintNr>0 then PrintNewpage;
                StartPage(34,0,0);
                PrintStand('Schlüsselverzeichnisse');
                if mj>0
                  then PrintLine('Monat '+GiveMonatStr(mj))
                  else Printline('laufende Proben');
                PrintNewline;
                SetSchrift(38,0,0,'');
        end;
    end;
begin
  mj:=GetMJ(4,2011); //GetMonatJahr(InputBox('Inhalt der Probendatei','Welcher Monat (0=aktuell) ?',''));
  if ValNr(LizPrgNummer)<>9999 then mj:=GetMJAusDat(DatumVali(Datum));
  mj:=GetMonatJahr(InputBox('Monat wählen','Archiv-Monat ',GiveMonatStr(mj)));
  if mj>0 then if ArchivExists(mj)=false then begin ZurInfo('Archiv ex. nicht'); exit; end;
  if mj>0
    then OpenArchiv(mj);
  Drucker:=TDru.Create();
  Drucker.Reset(0);
  Drucker.Titel:='Inhalt Schlüsselverzeichnis';
  with Drucker do
    begin
      Newkopf;
      PrintLine('ArProbenVz '+GiveMonatStr(mj));
      sh:='';
      ArProbenVz.FirstStr(st,sn,found);
      while found do
        begin
          if (PrintNr=0) or (PrintNr>48)
            then Newkopf;
          if Length(sh)>=100 then begin PrintLine(sh); sh:=''; end;
          sh:=sh+Lefts(st+':'+Stri(sn)+'          ',24);
          ArProbenVz.NextStr(st,sn,found);
        end;
      if Length(sh)>0 then PrintLine(sh);
      PrintNewline;

      PrintLine('ArProbPiVz '+GiveMonatStr(mj));
      sh:='';
      ArProbPiVz.FirstStr(st,sn,found);
      while found do
        begin
          if (PrintNr=0) or (PrintNr>48)
            then Newkopf;
          if Length(sh)>=100 then begin PrintLine(sh); sh:=''; end;
          sh:=sh+Lefts(st+':'+Stri(sn)+'                ',24);
          ArProbPiVz.NextStr(st,sn,found);
        end;
      if Length(sh)>0 then PrintLine(sh);
      PrintNewline;

      PrintLine('ArPruefVz '+GiveMonatStr(mj));
      sh:='';
      ArPruefVz.FirstStr(st,sn,found);
      while found do
        begin
          if (PrintNr=0) or (PrintNr>48)
            then Newkopf;
          if Length(sh)>=100 then begin PrintLine(sh); sh:=''; end;
          sh:=sh+Lefts(st+':'+Stri(sn)+'                ',24);
          ArPruefVz.NextStr(st,sn,found);
        end;
      if Length(sh)>0 then PrintLine(sh);
      PrintNewline;

      PrintLine('ArProbPbVz '+GiveMonatStr(mj));
      sh:='';
      ArProbPbVz.FirstStr(st,sn,found);
      while found do
        begin
          if (PrintNr=0) or (PrintNr>48)
            then Newkopf;
          if Length(sh)>=100 then begin PrintLine(sh); sh:=''; end;
          sh:=sh+Lefts(st+':'+Stri(sn)+'                ',24);
          ArProbPbVz.NextStr(st,sn,found);
        end;
      if Length(sh)>0 then PrintLine(sh);
      PrintNewline;

      PrintLine('ProbenVz lfd.');
      sh:='';
      ProbenVz.FirstStr(st,sn,found);
      while found do
        begin
          if (PrintNr=0) or (PrintNr>48)
            then Newkopf;
          if Length(sh)>=100 then begin PrintLine(sh); sh:=''; end;
          sh:=sh+Lefts(st+':'+Stri(sn)+'          ',24);
          ProbenVz.NextStr(st,sn,found);
        end;
      if Length(sh)>0 then PrintLine(sh);
      PrintNewline;

      PrintLine('ProbPiVz lfd.');
      sh:='';
      ProbPiVz.FirstStr(st,sn,found);
      while found do
        begin
          if (PrintNr=0) or (PrintNr>48)
            then Newkopf;
          if Length(sh)>=100 then begin PrintLine(sh); sh:=''; end;
          sh:=sh+Lefts(st+':'+Stri(sn)+'                ',24);
          ProbPiVz.NextStr(st,sn,found);
        end;
      if Length(sh)>0 then PrintLine(sh);
      PrintNewline;

      PrintLine('PruefVz lfd.');
      sh:='';
      PruefVz.FirstStr(st,sn,found);
      while found do
        begin
          if (PrintNr=0) or (PrintNr>48)
            then Newkopf;
          if Length(sh)>=100 then begin PrintLine(sh); sh:=''; end;
          sh:=sh+Lefts(st+':'+Stri(sn)+'                ',24);
          PruefVz.NextStr(st,sn,found);
        end;
      if Length(sh)>0 then PrintLine(sh);
      PrintNewline;

      PrintLine('ProbPbVz lfd.');
      sh:='';
      ProbPbVz.FirstStr(st,sn,found);
      while found do
        begin
          if (PrintNr=0) or (PrintNr>48)
            then Newkopf;
          if Length(sh)>=100 then begin PrintLine(sh); sh:=''; end;
          sh:=sh+Lefts(st+':'+Stri(sn)+'                ',24);
          ProbPbVz.NextStr(st,sn,found);
        end;
      if Length(sh)>0 then PrintLine(sh);
      PrintNewline;

      PrintLine('PvProbenVz lfd.');
      sh:='';
      PvProbenVz.FirstStr(st,sn,found);
      while found do
        begin
          if (PrintNr=0) or (PrintNr>48)
            then Newkopf;
          if Length(sh)>=100 then begin PrintLine(sh); sh:=''; end;
          sh:=sh+Lefts(st+':'+Stri(sn)+'          ',24);
          PvProbenVz.NextStr(st,sn,found);
        end;
      if Length(sh)>0 then PrintLine(sh);
      PrintNewline;

      PrintNewpage;
    end;
  Drucker.Preview;
  Drucker.Free;
end;

procedure TMain.InitKundenXML1Click(Sender: TObject);
begin
  TKundeManager.StaticInitXML(self.CurrentConString);
end;

//MD 27.09.2011 Beginn
procedure TMain.K1Click(Sender: TObject);
var JaNein : string;
begin
  if not CheckUniqueUser then
    exit;

  StatusZeile.Panels[1].Text:=gx('101:Es wird reorganisiert...');

  //XF 06.02.2015 Beginn ---> Sicherheitsfrage, um falsche Auswahl zu vermeiden
  JaNein:=InputBox('Sicherheitsfrage. Antwort: Ja oder Nein oder Exit','Vor reorganisierung, möchten Sie Kunden-Datei umbauen?','Exit');
  JaNein:=Strip(JaNein);
  if (LowerCase(JaNein)='exit') then exit;
  if (LowerCase(JaNein)='ja') then
    begin
      KundenUmbau;
      JaNein:=InputBox('Jetzt schliessen Sie LaDIS und beide DATEIEN UMBENENEN...','KUNDEN.DES --> ALT_KUNDEN.DES und KUNDEN_N.DES --> KUNDEN.DES','OK');
    end
  else
    begin
      //XF 06.02.2015 Ende
      //XF 06.02.2015 Beginn ---> Sicherheitsfrage, um falsche Auswahl zu vermeiden
      JaNein:=InputBox('Sicherheitsfrage. Antwort: Ja oder Nein','Möchten Sie jetzt Kunden-Datei reorganisieren?','Nein');
      JaNein:=Strip(JaNein);
      if (LowerCase(JaNein)='ja') then KundenReorganisieren;
    end;
  StatusZeile.Panels[1].Text:='';
end;

procedure TMain.KonsistenzprfungderProbendatei1Click(Sender: TObject);

begin
  calls.CheckKonsistenz
end;
//MD 27.09.2011 Ende

procedure TMain.TestCSV(sender: Tobject);
Var
  csvReader : TCSVReader;
  sData : TFileStream;
  i: Integer;
  Memo : TStringList;

Begin
//  Memo:= TStringlist.Create;
//  sData := TFileStream.Create('Sample.CSV',fmOpenRead);
//  csvReader := TCSVReader.Create (sData, ';');
//  csvReader.First; // Nach Änderung auf Veranlassung von Grenzgaenger nun notwendig. Dank an 'deadcandance'
//  Try
//    While not csvReader.Eof Do Begin
//      For i:=0 to csvReader.ColumnCount - 1 Do
//        Memo.Add (csvReader.Columns[i]);
//      csvReader.Next;
//    End;
//  Finally
//    csvReader.Free;
//    sData.Free;
//  End;
//  Memo.Free;
End;

//XF 08.05.2015 Beginn
procedure TMain.TimerHauptMenuTimer(Sender: TObject);
var today : TDateTime;
  Xhh,Ihh : Integer; // Stunde Aktuell/zu STOP LaDIS
  Xmm,Imm : Integer; // Minute Aktuell/zu STOP LaDIS
  Ipc     : Integer; // PC-Nr frei, fähig zu arbeiten. Alle anderen können NICHT LaDIS nutzen.
  Stl     : TStringlist;
  PathR   : String;
  SR      : TSearchRec;
begin
  //
  //
  //
  exit;
  //
  //
  STOP_BEFEHL := false;
  PathR := 'C:\Temp\STOP_LADIS_NOW.TXT'; //Rot Datei
  if FindFirst(PathR, faArchive, SR) <> 0 then exit;
  //
  try
    try
      Stl:=TStringlist.Create;
      if FileExists(PathR) then
        Stl.LoadFromFile(PathR);
      //
      Ihh := vali(Copy(Stl[0], 1, 3)); //Stunde
      Imm := vali(Copy(Stl[1], 1, 3)); //Minute
      Ipc := vali(Copy(Stl[2], 1, 3)); //PC-Nr fähig
      //
      today := Time;
      Xhh := vali(copy(TimeToStr(today), 1, 2));
      if (Xhh<Ihh) then exit;
      Xmm := vali(copy(TimeToStr(today), 4, 2));
      if ((Xhh=Ihh) and (Xmm<Imm)) then exit;
      //
      if (PcNr=Ipc) then exit; // Der kann arbeiten!
      //
      {
      STOP_BEFEHL := true;
      Application.Terminate;
      close;
      exit;
      }
      //
    finally
      Stl.Free;
    end;
  except
    exit;
  end;
  //
end;

procedure TMain.tmPbVersandOrdnerTimer(Sender: TObject);
var
  mPbOutOrdner : string;
begin
  TMitarbeiterOrdnerData.StaticSucheOrdner(Zugriff.Nummer, TOrdnerTyp.otPruefbericht, mPbOutOrdner);
  if(Trim(mPbOutOrdner) = '')
  // Keine Ordner durchsuchen, wenn das Versand-Formular geoeffnet ist.
  or TPbVersandForm.StaticInstanceIsActive
  then exit;

  PostMessage(Handle, cOnSyncOutOrdner, 0,0);
end;

//XF 08.05.2015 Beginn

//MD 19.04.2012 beginn
procedure TMain.AllesExportieren;
var fs1,fs2,fs3,fs4, fs5 : TFilestream;
    OutputFolder    : astring;
    mVonJahr: integer;

    procedure clV0(more:boolean; st:ansistring; var fs:TFilestream);
    var i : integer;
    begin
        repeat
          i:=Pos('"',st);
          if i>0 then st[i]:=' ';
        until i=0;
        repeat
          i:=Pos(#13,st);
          if i>0 then st[i]:='/';
        until i=0;
        if Pos(';',st) > 0
          then st:='"'+st+'"';                                                    //MD 19.04.2012 Falls Semikolon im Text, Text in "" einschließen
        if (Pos(',',st) > 0) and not(Pos('"',st) > 0)
          then st:='"'+st+'"';
        if (Pos(#0,st)>0) and not(Pos('"',st) > 0)
          then st:='"'+st+'"';                                                    //MD 12.06.2012 Das Null- Zeichen als Flagge für Text in "" einschließen
        st:=NoNull(st);
        if more
          then st:=st+';'
          else st:=st+#13#10;
        fs.Write(st[1],Length(st));
    end;

    procedure clV2(more,dotrim:boolean; st:ansistring; var fs:TFilestream);
    var i : integer;
    begin
        repeat
          i:=Pos(#1,st);
          if i>0 then st[i]:=' ';
        until i=0;
        repeat
          i:=Pos(#9,st);
          if i>0 then st[i]:=' ';
        until i=0;
        repeat
          i:=Pos(#10,st);
          if i>0 then st[i]:='/';
        until i=0;
        repeat
          i:=Pos(#13,st);
          if i>0 then st[i]:='/';
        until i=0;
        //if (Pos(#0,st)>0) and not(Pos('"',st) > 0) then st:='"'+st+'"';           //MD 12.06.2012 Das Null- Zeichen als Flagge für Text in "" einschließen
        st:=NoNull(st);

        i:=length(st);
        if (i>1) then
          if ((st[1]='"') and (st[i]='"')) then
          begin
            delete(st,i,1);
            delete(st,1,1);
          end;

        if dotrim
          then st:=strip(st);

        if more
          then st:=st+'#'+#254+'#'
          else st:=st+#13#10;

        fs.Write(st[1],Length(st));
    end;

    procedure cl(more:boolean; st:ansistring; var fs:TFilestream);
    begin
      if not(EXPORT_SQLSRV)
        then clV0(more, st, fs)
        else clV2(more, true, st, fs);
    end;

    procedure ExportProben(var fs1, fs2, fs3, fs4, fs5: TFilestream);
    var fn: string;
        PiSatz: ProbenType;
        VonMon, BisMon, mj: Word;
        st,sh: astring;
        sn, i: integer;
        found: boolean;
    begin
      fn:=NormDirVz+OutputFolder+'PROB.CSV';
      try
        fs1:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs1:=nil;
      end;
      if fs1=nil then Exit;
      //Kopf der Datei
      CL(true,'PInr          ',fs1);
      CL(true,'PIDat         ',fs1);
      CL(true,'PILfd         ',fs1);
      CL(true,'KundenNummer0 ',fs1);
      CL(true,'KundenNummer1 ',fs1);
      CL(true,'KundenNummer2 ',fs1);
      CL(true,'KopieNr       ',fs1);
      CL(true,'StrukturKey   ',fs1);
      CL(true,'Abgeschlossen ',fs1);
      CL(true,'Gesamtergebnis',fs1);
      CL(true,'VorlaeufigKz  ',fs1);
      CL(true,'PVDat         ',fs1);
      CL(true,'PVLfd         ',fs1);
      CL(true,'WDDruckStufe  ',fs1);
      CL(true,'ErfassKz      ',fs1);
      CL(true,'ProbenEingang ',fs1);
      CL(true,'VerfallDat    ',fs1);
      CL(true,'EingangPer    ',fs1);
      CL(true,'Verpackung    ',fs1);
      CL(true,'Anzahl        ',fs1);
      CL(true,'Temperatur    ',fs1);
      CL(true,'Sicherung     ',fs1);
      CL(true,'Sichtpruefung ',fs1);
      CL(true,'Infos         ',fs1);
      CL(true,'Produkt       ',fs1);
      CL(true,'Charge1       ',fs1);
      CL(true,'Charge2       ',fs1);
      CL(true,'Probenentnahme',fs1);
      CL(true,'TerminDat     ',fs1);
      CL(true,'TerminZeit    ',fs1);
      CL(true,'IntFirma      ',fs1);
      CL(true,'IntLandKz     ',fs1);
      CL(true,'LagerraumKz   ',fs1);
      CL(true,'HerkunftslandKz  ',fs1);
      CL(true,'IntKopierGrund   ',fs1);
      CL(true,'PaBemerkung ',fs1);
      CL(true,'Siegelnummer ',fs1);
      CL(true,'ProbLagerZeit',fs1);
      CL(true,'Historie',fs1);
      CL(false,'VersenderLand',fs1);

      fn:=NormDirVz+OutputFolder+'PRUEFAUFTR.CSV';
      try
        fs2:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs2:=nil;
      end;
      if fs2=nil then Exit;
      CL(true,'PINr           ',fs2);
      CL(true,'P_ULfd         ',fs2);
      CL(true,'Art            ',fs2);
      CL(true,'PaNr           ',fs2);
      CL(true,'PBDat          ',fs2);
      CL(true,'PBLfd          ',fs2);
      CL(true,'ULfd           ',fs2);
      CL(true,'Status         ',fs2);
      CL(true,'PruefErgebnis  ',fs2);
      CL(true,'Abgesendet     ',fs2);
      CL(true,'FibuAusgegeben_',fs2);
      CL(true,'FuerKunde      ',fs2);
      CL(true,'NachuntersuchNr',fs2);
      CL(true,'WennDannTabNr  ',fs2);
      CL(true,'TerminDat      ',fs2);
      CL(true,'TerminZeit     ',fs2);
      CL(true,'TempSnr        ',fs2);
      CL(true,'ABSent         ',fs2);                                           //XF 28.08.2014
      CL(true,'StatusLabor    ',fs2);                                           //XF 28.08.2014
      CL(true,'FuerKundeZ1    ',fs2);                                           //XF 26.09.2017
      CL(true,'FuerKundeZ2    ',fs2);                                           //XF 26.09.2017
      CL(true,'Genehmigt      ',fs2);                                           //XF 26.09.2017
      CL(false,'ZusatzPB4KundNr',fs2);                                          //XF 27.09.2017

      fn:=NormDirVz+OutputFolder+'WENNDANN.CSV';
      try
        fs3:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs3:=nil;
      end;
      if fs3=nil then Exit;
      CL(true,'PINr'       ,fs3);
      CL(true,'Art        ',fs3);
      CL(true,'WdWer      ',fs3);
      CL(true,'WdGrp      ',fs3);
      CL(true,'WdDat      ',fs3);
      CL(true,'TerminDat  ',fs3);
      CL(false,'TerminZeit ',fs3);

      fn:=NormDirVz+OutputFolder+'NACHUNTER.CSV';
      try
        fs4:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs4:=nil;
      end;
      if fs4=nil then Exit;
      CL(true,'PINr      ',fs4);
      CL(true,'NachUntNr ',fs4);
      CL(true,'NachAm    ',fs4);
      CL(true,'TerminDat ',fs4);
      CL(true,'TerminZeit',fs4);
      CL(true,'NachWer   ',fs4);
      CL(False,'NachPer   ',fs4);

      fn:=NormDirVz+OutputFolder+'PROB_EXTRAFIELDS.CSV';
      try
        fs5:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs5:=nil;
      end;
      if fs5=nil then Exit;
      CL(true,'PINr',fs5);
      CL(true,'DruckKz',fs5);
      CL(true,'OnHold',fs5);
      CL(true,'Nachmuster',fs5);
      CL(true,'SPBVers',fs5);
      CL(true,'SPB_PAs',fs5);
      CL(true,'SPB_Dat',fs5);
      CL(False,'SPB_Beurteilung',fs5);

      //nun die Daten wegschreiben
      //zuerst die Archive
      VonMon:=GetMJ(5,mVonJahr);                                                    //MD 29.12.2011 Komplettes Archiv durchsuchen
      //VonMon:=GetMJ(5,2017);                                                    //XF 26.09.2017 TEST TEST TEST

      BisMon:=GetMjAusDat(Datumvali(Datum));
      if BisMon>GetMJ(12,2050) then BisMon:=GetMJ(12,2050);

      for mj:=VonMon to BisMon do
        if ArchivExists(mj)
          then
            begin
              OpenArchiv(mj);
              ArProbPiVz.FirstStr(st,sn,found);
              while found do
                begin
                  LoadArProbe(sn,PiSatz);
                  With PiSatz do
                    if PiDat > 0
                      then
                        begin
                          CL(true,GetPiKey(PIDat,PILfd),fs1);
                          CL(true,DatumStri(PIDat),fs1);
                          CL(true,Stri(PILfd),fs1);
                          CL(true,Stri(KundenNummer0),fs1);
                          CL(true,Stri(KundenNummer1),fs1);
                          CL(true,Stri(KundenNummer2),fs1);
                          CL(true,Stri(KopieNr),fs1);
                          CL(true,DecodeStruktur(StrukturKey, True),fs1);
                          CL(true,stri(Abgeschlossen),fs1);
                          CL(true,Stri(Gesamtergebnis),fs1);
                          CL(true,Stri(VorlaeufigKz),fs1);
                          CL(true,Datumstri(PVDat),fs1);
                          CL(true,Stri(PVLfd),fs1);
                          CL(true,Stri(WDDruckStufe),fs1);
                          CL(true,Stri(ErfassKz),fs1);
                          CL(true,DatumStri(ProbenEingang),fs1);
                          CL(true,DatumStri(VerfallDat),fs1);
                          CL(true,Stri(EingangPer),fs1);
                          CL(true,Stri(Verpackung),fs1);
                          CL(true,Anzahl,fs1);
                          CL(true,Temperatur,fs1);
                          CL(true,Stri(Sicherung),fs1);
                          CL(true,Sichtpruefung,fs1);
                          GetStr(sh,Infos,SizeOf(Infos));
                          CL(true,sh,fs1);
                          CL(true,Produkt,fs1);
                          CL(true,Charge1,fs1);
                          CL(true,Charge2,fs1);
                          CL(true,Probenentnahme,fs1);
                          CL(true,DatumStri(TerminDat),fs1);
                          CL(true,ZeitStri(TerminZeit),fs1);
                          CL(true,IntFirma,fs1);
                          CL(true,IntLandKz,fs1);
                          CL(true,Stri(LagerraumKz),fs1);
                          CL(true,HerkunftslandKz,fs1);
                          CL(true,IntKopierGrund,fs1);
                          GetStr(sh,PaBemerkung,SizeOf(PaBemerkung));
                          CL(true,sh,fs1);
                          CL(true,Siegelnummer,fs1);
                          CL(true,Stri(ProbLagerZeit),fs1);
                          GetStr(sh,Historie,SizeOf(Historie));
                          CL(true,sh,fs1);                                      //MD 09.04.2014
                          //CL(false,VersenderLandKz,fs1);                        //MD 09.04.2014
                          if Trim(VersenderLandKz) = '' then                    //XF 28.09.2015
                            CL(false,'_',fs1)                                   //XF 28.09.2015
                          else                                                  //XF 28.09.2015
                            CL(false,VersenderLandKz,fs1);                      //XF 28.09.2015

                          //
                          CL(true, GetPiKey(PIDat,PILfd), fs5);
                          CL(true, stri(DruckKz), fs5);
                          CL(true, stri(OnHold), fs5);
                          CL(true, stri(Nachmuster), fs5);
                          CL(true, stri(SPBVers), fs5);
                          GetStr(sh, SPB_PAs,SizeOf(SPB_PAs));
                          CL(true, sh, fs5);
                          CL(true, DatumStri(SPB_Dat), fs5);
                          GetStr(sh, SPB_Beurteilung,SizeOf(SPB_Beurteilung));
                          CL(False, sh, fs5);
                          //

                          for i := 1 to MaxPruefauftrag do
                            begin
                              if Pruefauftrag[i].Art>0
                                then
                                  begin
                                    CL(true,GetPiKey(PIDat,PILfd),fs2);
                                    CL(true,stri(i),fs2);
                                    CL(true,Stri(Pruefauftrag[i].Art),fs2);
                                    CL(true,Stri(Pruefauftrag[i].PaNr),fs2);
                                    CL(true,DatumStri(Pruefauftrag[i].PBDat),fs2);
                                    CL(true,Stri(Pruefauftrag[i].PBLfd),fs2);
                                    CL(true,Stri(Pruefauftrag[i].ULfd),fs2);
                                    CL(true,Stri(Pruefauftrag[i].Status),fs2);
                                    CL(true,Stri(Pruefauftrag[i].PruefErgebnis),fs2);
                                    CL(true,Stri(Pruefauftrag[i].Abgesendet),fs2);
                                    CL(true,Stri(Pruefauftrag[i].FibuAusgegeben_),fs2);
                                    CL(true,Stri(Pruefauftrag[i].FuerKunde),fs2);
                                    CL(true,Stri(Pruefauftrag[i].NachuntersuchNr),fs2);
                                    CL(true,Stri(Pruefauftrag[i].WennDannTabNr),fs2);
                                    CL(true,DatumStri(Pruefauftrag[i].TerminDat),fs2);
                                    CL(true,ZeitStri(Pruefauftrag[i].TerminZeit),fs2);
                                    CL(true,stri(Pruefauftrag[i].TempSnr),fs2);
                                    CL(true,stri(Pruefauftrag[i].ABSent), fs2);            //XF 28.08.2014
                                    CL(true,stri(Pruefauftrag[i].StatusLabor),fs2);        //XF 28.08.2014
                                    CL(true,'0',fs2);                                      //XF 26.09.2017
                                    CL(true,'0',fs2);                                      //XF 26.09.2017
                                    CL(true,stri(Pruefauftrag[i].Genehmigt),fs2);          //XF 26.09.2017
                                    CL(false,stri(Pruefauftrag[i].ZusatzPB4KundNr),fs2);   //XF 27.09.2017
                                  end;
                            end;

                          for i := 1 to 20 do
                            begin
                              if WennDannTab[i].Art>0
                                then
                                  begin
                                    CL(true,GetPiKey(PIDat,PILfd),fs3);
                                    CL(true,Stri(WennDannTab[i].Art),fs3);
                                    CL(true,Stri(WennDannTab[i].WdWer),fs3);
                                    CL(true,Stri(WennDannTab[i].WdGrp),fs3);
                                    CL(true,DatumStri(WennDannTab[i].WdDat),fs3);
                                    CL(true,DatumStri(WennDannTab[i].TerminDat),fs3);
                                    CL(false,ZeitStri(WennDannTab[i].TerminZeit),fs3);
                                  end;
                            end;

                          for i := 1 to 10 do
                            begin
                              if NachuntersuchTab[i].NachWer>0
                                then
                                  begin
                                    CL(true,GetPiKey(PIDat,PILfd),fs4);
                                    CL(true,Stri(I),fs4);
                                    CL(true,DatumStri(NachuntersuchTab[i].NachAm),fs4);
                                    CL(true,DatumStri(NachuntersuchTab[i].TerminDat),fs4);
                                    CL(true,ZeitStri(NachuntersuchTab[i].TerminZeit),fs4);
                                    CL(true,Stri(NachuntersuchTab[i].NachWer),fs4);
                                    CL(false,Stri(NachuntersuchTab[i].NachPer),fs4);
                                  end;
                            end;

                        end;
                     ArProbPiVz.NextStr(st,sn,found);
                    end;
            end;

        //nun die Aktuellen Daten exportiern
        ProbPiVz.FirstStr(st,sn,found);
        while found do
          begin
            LoadProbe(sn,PiSatz);
            With PiSatz do
              if PiDat > 0
                then
                  begin
                    CL(true,GetPiKey(PIDat,PILfd),fs1);
                    CL(true,DatumStri(PIDat),fs1);
                    CL(true,Stri(PILfd),fs1);
                    CL(true,Stri(KundenNummer0),fs1);
                    CL(true,Stri(KundenNummer1),fs1);
                    CL(true,Stri(KundenNummer2),fs1);
                    CL(true,Stri(KopieNr),fs1);
                    CL(true,DecodeStruktur(StrukturKey, True),fs1);
                    CL(true,stri(Abgeschlossen),fs1);
                    CL(true,Stri(Gesamtergebnis),fs1);
                    CL(true,Stri(VorlaeufigKz),fs1);
                    CL(true,Datumstri(PVDat),fs1);
                    CL(true,Stri(PVLfd),fs1);
                    CL(true,Stri(WDDruckStufe),fs1);
                    CL(true,Stri(ErfassKz),fs1);
                    CL(true,DatumStri(ProbenEingang),fs1);
                    CL(true,DatumStri(VerfallDat),fs1);
                    CL(true,Stri(EingangPer),fs1);
                    CL(true,Stri(Verpackung),fs1);
                    CL(true,Anzahl,fs1);
                    CL(true,Temperatur,fs1);
                    CL(true,Stri(Sicherung),fs1);
                    CL(true,Sichtpruefung,fs1);
                    GetStr(sh,Infos,SizeOf(Infos));
                    CL(true,sh,fs1);
                    CL(true,Produkt,fs1);
                    CL(true,Charge1,fs1);
                    CL(true,Charge2,fs1);
                    CL(true,Probenentnahme,fs1);
                    CL(true,DatumStri(TerminDat),fs1);
                    CL(true,ZeitStri(TerminZeit),fs1);
                    CL(true,IntFirma,fs1);
                    CL(true,IntLandKz,fs1);
                    CL(true,Stri(LagerraumKz),fs1);
                    CL(true,HerkunftslandKz,fs1);
                    CL(true,IntKopierGrund,fs1);
                    GetStr(sh,PaBemerkung,SizeOf(PaBemerkung));
                    CL(true,sh,fs1);
                    CL(true,Siegelnummer,fs1);
                    CL(true,Stri(ProbLagerZeit),fs1);
                    GetStr(sh,Historie,SizeOf(Historie));
                    CL(true,sh,fs1);                                            //XF 29.04.2015
                    if Trim(VersenderLandKz) = '' then                          //XF 29.09.2015
                      CL(false,'_',fs1)                                         //XF 29.09.2015
                    else                                                        //XF 29.09.2015
                      CL(false,VersenderLandKz,fs1);                            //XF 29.09.2015


                    //
                    CL(true, GetPiKey(PIDat,PILfd), fs5);
                    CL(true, stri(DruckKz), fs5);
                    CL(true, stri(OnHold), fs5);
                    CL(true, stri(Nachmuster), fs5);
                    CL(true, stri(SPBVers), fs5);
                    GetStr(sh, SPB_PAs,SizeOf(SPB_PAs));
                    CL(true, sh, fs5);
                    CL(true, DatumStri(SPB_Dat), fs5);
                    GetStr(sh, SPB_Beurteilung,SizeOf(SPB_Beurteilung));
                    CL(False, sh, fs5);
                    //

                    for i := 1 to MaxPruefauftrag do
                      begin
                        if Pruefauftrag[i].Art>0
                          then
                            begin
                              CL(true,GetPiKey(PIDat,PILfd),fs2);
                              CL(true,stri(i),fs2);
                              CL(true,Stri(Pruefauftrag[i].Art),fs2);
                              CL(true,Stri(Pruefauftrag[i].PaNr),fs2);
                              CL(true,DatumStri(Pruefauftrag[i].PBDat),fs2);
                              CL(true,Stri(Pruefauftrag[i].PBLfd),fs2);
                              CL(true,Stri(Pruefauftrag[i].ULfd),fs2);
                              CL(true,Stri(Pruefauftrag[i].Status),fs2);
                              CL(true,Stri(Pruefauftrag[i].PruefErgebnis),fs2);
                              CL(true,Stri(Pruefauftrag[i].Abgesendet),fs2);
                              CL(true,Stri(Pruefauftrag[i].FibuAusgegeben_),fs2);
                              CL(true,Stri(Pruefauftrag[i].FuerKunde),fs2);
                              CL(true,Stri(Pruefauftrag[i].NachuntersuchNr),fs2);
                              CL(true,Stri(Pruefauftrag[i].WennDannTabNr),fs2);
                              CL(true,DatumStri(Pruefauftrag[i].TerminDat),fs2);
                              CL(true,ZeitStri(Pruefauftrag[i].TerminZeit),fs2);
                              CL(true,stri(Pruefauftrag[i].TempSnr),fs2);
                              CL(true,stri(Pruefauftrag[i].ABSent), fs2);             //XF 28.08.2014
                              CL(true,stri(Pruefauftrag[i].StatusLabor),fs2);         //XF 28.08.2014
                              CL(true,'0',fs2);                                       //XF 26.09.2017
                              CL(true,'0',fs2);                                       //XF 26.09.2017
                              CL(true,stri(Pruefauftrag[i].Genehmigt),fs2);           //XF 26.09.2017
                              CL(false,stri(Pruefauftrag[i].ZusatzPB4KundNr),fs2);    //XF 27.09.2017
                            end;
                      end;

                    for i := 1 to 20 do
                      begin
                        if WennDannTab[i].Art>0
                          then
                            begin
                              CL(true,GetPiKey(PIDat,PILfd),fs3);
                              CL(true,Stri(WennDannTab[i].Art),fs3);
                              CL(true,Stri(WennDannTab[i].WdWer),fs3);
                              CL(true,Stri(WennDannTab[i].WdGrp),fs3);
                              CL(true,DatumStri(WennDannTab[i].WdDat),fs3);
                              CL(true,DatumStri(WennDannTab[i].TerminDat),fs3);
                              CL(false,ZeitStri(WennDannTab[i].TerminZeit),fs3);
                            end;
                      end;

                    for i := 1 to 10 do
                      begin
                        if NachuntersuchTab[i].NachWer>0
                          then
                            begin
                              CL(true,GetPiKey(PIDat,PILfd),fs4);
                              CL(true,Stri(I),fs4);
                              CL(true,DatumStri(NachuntersuchTab[i].NachAm),fs4);
                              CL(true,DatumStri(NachuntersuchTab[i].TerminDat),fs4);
                              CL(true,ZeitStri(NachuntersuchTab[i].TerminZeit),fs4);
                              CL(true,Stri(NachuntersuchTab[i].NachWer),fs4);
                              CL(false,Stri(NachuntersuchTab[i].NachPer),fs4);
                            end;
                      end;

                  end;
               ProbPiVz.NextStr(st,sn,found);
              end;
      fs1.Free;
      fs2.Free;
      fs3.Free;
      fs4.Free;
      fs5.Free;
    end;
//Ende Eportproben

    procedure ExportPruef(var fs1, fs2: TFilestream);
    var fn: string;
        PrSatz: PruefType;
        VonMon, BisMon, mj: Word;
        st, sh: astring;
        sn, snpi, i, AnzahlWerte: integer;
        found: boolean;
        Ansatz:AnalyseType;
        Pisatz: ProbenType;
        ds : string;
    begin

      {
      fn:=NormDirVz+OutputFolder+'MESSWERT_PRUEF.CSV';
      try
        fs2:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
        fs2.Size:=0;
      except
        fs2:=nil;
      end;
      if fs2=nil then Exit;
      CL(true,'PiNr         ',fs2);
      CL(true,'ULfd         ',fs2);
      CL(true,'ParaNr       ',fs2);
      CL(true,'PANr         ',fs2);
      CL(true,'Eingetragen  ',fs2);
      CL(true,'Ergebnis     ',fs2);
      CL(true,'FixListItem  ',fs2);
      CL(true,'VarListItem  ',fs2);
      CL(true,'WerListItem  ',fs2);
      CL(true,'Wert         ',fs2);
      CL(true,'MinWertGruen ',fs2);
      CL(true,'MaxWertGruen ',fs2);
      CL(true,'MinWertGelb  ',fs2);
      CL(true,'MaxWertGelb  ',fs2);
      CL(true,'MaxWertNn    ',fs2);
      CL(true,'MaxWertNb    ',fs2);
      CL(true,'Einheit      ',fs2);
      CL(true,'dp           ',fs2);
      CL(true,'EingetragenB  ',fs2);
      CL(false,'Altern.Methode',fs2);                                           //MD 06.11.2012
      }
      //
      VonMon:=GetMJ(5,mVonJahr);                                                    //MD 29.12.2011 Komplettes Archiv durchsuchen
      //VonMon:=GetMJ(7,2017);                                                  //XF... testing
      BisMon:=GetMjAusDat(Datumvali(Datum));
      if BisMon>GetMJ(12,2050) then BisMon:=GetMJ(12,2050);
      //
      //
      //
      for mj:=VonMon to BisMon do
      begin
          if ArchivExists(mj) then
          begin
             try
                // Speichern jedes monat in einer Datei...
                ds:=Stri(getjahr(mj))+Rights('0'+Stri(GetMonat(mj)),2);
                //fn:=NormDirVz+OutputFolder+'MESSWERT_PRUEF_'+stri(getjahr(mj))+Stri(GetMonat(mj))+'.CSV';

                fn:=NormDirVz+OutputFolder+'PRUEF_'+ds+'.CSV';
                try
                  fs1:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
                  fs1.Size:=0;
                except
                  fs1:=nil;
                end;
                if fs1=nil then Exit;
                //Kopf der Datei
                CL(true,'PiNr           ',fs1);
                CL(true,'PiDat          ',fs1);
                CL(true,'PiLfd          ',fs1);
                CL(true,'ULfd           ',fs1);
                CL(true,'PbDat          ',fs1);
                CL(true,'PbLfd          ',fs1);
                CL(true,'PbKorrNr       ',fs1);
                CL(true,'PaNr           ',fs1);
                CL(true,'Analyseart     ',fs1);
                CL(true,'UnterschriftNr ',fs1);
                CL(true,'Status         ',fs1);
                CL(true,'GesamtErgebnis ',fs1);
                CL(true,'Akkreditiert   ',fs1);
                CL(true,'Unterauftrag   ',fs1);
                CL(true,'UnterauftragWer',fs1);
                CL(true,'Beginn_Wer   ',fs1);
                CL(true,'Beginn_Dat   ',fs1);
                CL(true,'Beginn_Zeit  ',fs1);
                CL(true,'Ende_Wer   ',fs1);
                CL(true,'Ende_Dat   ',fs1);
                CL(true,'Ende_Zeit  ',fs1);
                CL(true,'Beurteilung   ',fs1);
                CL(true,'AbschlussDat  ',fs1);
                CL(true,'ErfassKz      ',fs1);
                CL(true,'KundenAuftrag ',fs1);
                CL(true,'VersDatum     ',fs1);
                CL(true,'ErgebnisTextNrArr1',fs1);
                CL(true,'ErgebnisTextNrArr2',fs1);
                CL(true,'ErgebnisTextNrArr3',fs1);
                CL(true,'ErgebnisTextNrArr4',fs1);
                CL(true,'ErgebnisTextNrArr5',fs1);
                CL(true,'Historie',fs1);
                CL(true,'PBNr',fs1);
                CL(true,'Monat',fs1);
                CL(true,'Satz_Nr',fs1);
                CL(true,'PBGenehm_Genehmigt',fs1);                                        //XF 28.08.2014
                CL(true,'PBGenehm_Wer',fs1);                                              //XF 28.08.2014
                CL(true,'PBGenehm_Dat',fs1);                                              //XF 28.08.2014
                CL(true,'PBGenehm_Zeit',fs1);                                             //XF 28.08.2014
                CL(true,'PiInLabor_Status',fs1);                                          //XF 28.08.2014
                CL(true,'PiInLabor_WerIn',fs1);                                           //XF 28.08.2014
                CL(true,'PiInLabor_DatIn',fs1);                                           //XF 28.08.2014
                CL(true,'PiInLabor_ZeitIn',fs1);                                          //XF 28.08.2014
                CL(true,'PiInLabor_WerAus',fs1);                                          //XF 28.08.2014
                CL(true,'PiInLabor_DatAus',fs1);                                          //XF 28.08.2014
                CL(true,'PiInLabor_ZeitAus',fs1);                                         //XF 28.08.2014
                CL(False,'POA',fs1);                                                      //MS 08.10.2020

              fn:=NormDirVz+OutputFolder+'MESSWERT_PRUEF_'+ds+'.CSV';
              try
                  fs2:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
                  fs2.Size:=0;
              except
                  fs2:=nil;
              end;
              if fs2=nil then Exit;
              CL(true,'PiNr         ',fs2);
              CL(true,'ULfd         ',fs2);
              CL(true,'ParaNr       ',fs2);
              CL(true,'PANr         ',fs2);
              CL(true,'Eingetragen  ',fs2);
              CL(true,'Ergebnis     ',fs2);
              CL(true,'FixListItem  ',fs2);
              CL(true,'VarListItem  ',fs2);
              CL(true,'WerListItem  ',fs2);
              CL(true,'Wert         ',fs2);
              CL(true,'MinWertGruen ',fs2);
              CL(true,'MaxWertGruen ',fs2);
              CL(true,'MinWertGelb  ',fs2);
              CL(true,'MaxWertGelb  ',fs2);
              CL(true,'MaxWertNn    ',fs2);
              CL(true,'MaxWertNb    ',fs2);
              CL(true,'Einheit      ',fs2);
              CL(true,'dp           ',fs2);
              CL(true,'EingetragenB  ',fs2);
              CL(false,'Altern.Methode',fs2);
              //
              OpenArchiv(mj);
//            trace('Verarbeite Archiv '+ Stri(GetMonat(mj))+'/'+stri(getjahr(mj)));
              ArPruefVz.FirstStr(st,sn,found);
              while found do
              begin
                  LoadArPruef(sn,PrSatz);
                  With PrSatz do
                  begin
                      if PiDat > 0 then
                      begin
                          //
                          CL(true,GetPiKey(PIDat,PILfd),fs1);
                          CL(true,DatumStri(PiDat),fs1);
                          CL(true,Stri(PiLfd),fs1);
                          CL(true,Stri(ULfd),fs1);
                          CL(true,DatumStri(PbDat),fs1);
                          CL(true,Stri(PbLfd),fs1);
                          CL(true,Stri(PbKorrNr),fs1);
                          CL(true,Stri(PaNr),fs1);
                          CL(true,Stri(Analyseart),fs1);
                          CL(true,Stri(UnterschriftNr),fs1);
                          CL(true,Stri(Status),fs1);
                          CL(true,Stri(GesamtErgebnis),fs1);
                          CL(true,Stri(Akkreditiert),fs1);
                          CL(true,Stri(Unterauftrag),fs1);
                          CL(true,Stri(UnterauftragWer),fs1);
                          CL(true,Stri(Beginn.Wer),fs1);
                          CL(true,DatumStri(Beginn.Dat),fs1);
                          CL(true,ZeitStri(Beginn.Zeit),fs1);
                          CL(true,Stri(Ende.Wer),fs1);
                          CL(true,DatumStri(Ende.Dat),fs1);
                          CL(true,ZeitStri(Ende.Zeit),fs1);
                          GetStr(sh, Beurteilung, SizeOf(Beurteilung));
                          CL(true,sh,fs1);
                          CL(true,DatumStri(AbschlussDat),fs1);
                          CL(true,Stri(ErfassKz),fs1);
                          CL(true,KundenAuftrag ,fs1);
                          CL(true,DatumStri(VersDatum),fs1);
                          CL(true,Stri(ErgebnisTextNrArr[1]),fs1);
                          CL(true,Stri(ErgebnisTextNrArr[2]),fs1);
                          CL(true,Stri(ErgebnisTextNrArr[3]),fs1);
                          CL(true,Stri(ErgebnisTextNrArr[4]),fs1);
                          CL(true,Stri(ErgebnisTextNrArr[5]),fs1);
                          GetStr(sh, Historie, SizeOf(Historie));
                          CL(True,sh,fs1);
                          CL(True,cxPB+GetPiKey(PBDat,PBLfd),fs1);
                          CL(True,GiveMonatStr(mj),fs1);
                          CL(True,stri(sn),fs1);
                          //XF 28.08.2014 Beginn
                          CL(True,stri(PBGenehmigung.Genehmigt),fs1);
                          CL(True,stri(PBGenehmigung.Wer),fs1);
                          CL(True,DatumStri(PBGenehmigung.Dat),fs1);
                          CL(True,ZeitStri(PBGenehmigung.Zeit),fs1);
                          CL(True,stri(PiInLabor.Status),fs1);
                          CL(True,stri(PiInLabor.WerIn),fs1);
                          CL(True,DatumStri(PiInLabor.DatIn),fs1);
                          CL(True,ZeitStri(PiInLabor.ZeitIn),fs1);
                          CL(True,stri(PiInLabor.WerAus),fs1);
                          CL(True,DatumStri(PiInLabor.DatAus),fs1);
                          //XF 28.08.2014 Ende
                          // MS 08.10.2020
                          CL(True,ZeitStri(PiInLabor.ZeitAus),fs1);
                          CL(False,stri(POA),fs1);
                          //
                          snpi:=ArProbPiVz.ReadStr(GetPiKey(PIDat,PILfd));
                          ReadDatenSatz(fArProben,snpi,PiSatz);
                          getanalyseart(PiSatz.PruefAuftrag[ULfd].Art,AnSatz);
                          Anzahlwerte:=Ansatz.AnzahlWerte;
                          //
                          for I := 1 to Anzahlwerte do
                          begin
                              if ((Messwert[I].FixListItem > 0) or
                                 (Messwert[I].VarListItem > 0) or
                                 (BestGrenzen[I].Eingetragen = 27) or
                                 (Messwert[I].Eingetragen > 0) or
                                 (Messwert[I].Wert > 0) or
                                 (Length(Strip(BestGrenzen[I].Einheit)) > 0)) then
                              begin
                                  CL(true,GetPiKey(PIDat,PILfd),fs2);
                                  CL(true,Stri(ULfd),fs2);
                                  CL(true,Stri(I),fs2);
                                  CL(true,Stri(PANr),fs2);
                                  CL(true,Stri(Messwert[I].Eingetragen),fs2);
                                  CL(true,Stri(Messwert[I].Ergebnis),fs2);
                                  CL(true,Stri(Messwert[I].FixListItem),fs2);
                                  CL(true,Stri(Messwert[I].VarListItem),fs2);
                                  CL(true,Stri(Messwert[I].WerListItem),fs2);
                                  CL(true,Strr(Messwert[I].Wert),fs2);
                                  CL(true,Strr(BestGrenzen[I].MinWertGruen),fs2);
                                  CL(true,Strr(BestGrenzen[I].MaxWertGruen),fs2);
                                  CL(true,Strr(BestGrenzen[I].MinWertGelb),fs2);
                                  CL(true,Strr(BestGrenzen[I].MaxWertGelb),fs2);
                                  CL(true,Strr(BestGrenzen[I].MaxWertNn),fs2);
                                  CL(true,Strr(BestGrenzen[I].MaxWertNb),fs2);
                                  CL(true,BestGrenzen[I].Einheit,fs2);
                                  CL(true,Stri(BestGrenzen[I].dp),fs2);
                                  CL(true,Stri(BestGrenzen[I].Eingetragen),fs2);
                                  CL(false,Stri(Messwert[I].EnAltMeth),fs2);  //MD 06.11.2012
                              end;
                          end;
                          //
                      end;
                      ArPruefVz.NextStr(st,sn,found);
                  end;
              end;
             finally
              if Assigned(fs1) then
                 FreeAndNil(fs1);
              if Assigned(fs2) then
                 FreeAndNil(fs2);
             end;
          end;
      end; // for mj:=VonMon to BisMon do
      CloseArchiv;
      //
      //
      //
      // Speichern jedes monat in einer Datei...
      fn:=NormDirVz+OutputFolder+'PRUEF_000000.CSV';
      try
        fs1:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
        fs1.Size:=0;
      except
        fs1:=nil;
      end;
      try
        if fs1=nil then Exit;
        fn:=NormDirVz+OutputFolder+'MESSWERT_PRUEF_000000.CSV';
        try
            fs2:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
            fs2.Size:=0;
        except
            fs2:=nil;
        end;

        if fs2=nil then Exit;

        CL(true,'PiNr           ',fs1);
        CL(true,'PiDat          ',fs1);
        CL(true,'PiLfd          ',fs1);
        CL(true,'ULfd           ',fs1);
        CL(true,'PbDat          ',fs1);
        CL(true,'PbLfd          ',fs1);
        CL(true,'PbKorrNr       ',fs1);
        CL(true,'PaNr           ',fs1);
        CL(true,'Analyseart     ',fs1);
        CL(true,'UnterschriftNr ',fs1);
        CL(true,'Status         ',fs1);
        CL(true,'GesamtErgebnis ',fs1);
        CL(true,'Akkreditiert   ',fs1);
        CL(true,'Unterauftrag   ',fs1);
        CL(true,'UnterauftragWer',fs1);
        CL(true,'Beginn_Wer   ',fs1);
        CL(true,'Beginn_Dat   ',fs1);
        CL(true,'Beginn_Zeit  ',fs1);
        CL(true,'Ende_Wer   ',fs1);
        CL(true,'Ende_Dat   ',fs1);
        CL(true,'Ende_Zeit  ',fs1);
        CL(true,'Beurteilung   ',fs1);
        CL(true,'AbschlussDat  ',fs1);
        CL(true,'ErfassKz      ',fs1);
        CL(true,'KundenAuftrag ',fs1);
        CL(true,'VersDatum     ',fs1);
        CL(true,'ErgebnisTextNrArr1',fs1);
        CL(true,'ErgebnisTextNrArr2',fs1);
        CL(true,'ErgebnisTextNrArr3',fs1);
        CL(true,'ErgebnisTextNrArr4',fs1);
        CL(true,'ErgebnisTextNrArr5',fs1);
        CL(true,'Historie',fs1);
        CL(true,'PBNr',fs1);
        CL(true,'Monat',fs1);
        CL(true,'Satz_Nr',fs1);
        CL(true,'PBGenehm_Genehmigt',fs1);                                        //XF 28.08.2014
        CL(true,'PBGenehm_Wer',fs1);                                              //XF 28.08.2014
        CL(true,'PBGenehm_Dat',fs1);                                              //XF 28.08.2014
        CL(true,'PBGenehm_Zeit',fs1);                                             //XF 28.08.2014
        CL(true,'PiInLabor_Status',fs1);                                          //XF 28.08.2014
        CL(true,'PiInLabor_WerIn',fs1);                                           //XF 28.08.2014
        CL(true,'PiInLabor_DatIn',fs1);                                           //XF 28.08.2014
        CL(true,'PiInLabor_ZeitIn',fs1);                                          //XF 28.08.2014
        CL(true,'PiInLabor_WerAus',fs1);                                          //XF 28.08.2014
        CL(true,'PiInLabor_DatAus',fs1);                                          //XF 28.08.2014
        //MS 08.10.2020
        CL(true,'PiInLabor_ZeitAus',fs1);
        CL(false,'POA',fs1);

        CL(true,'PiNr         ',fs2);
        CL(true,'ULfd         ',fs2);
        CL(true,'ParaNr       ',fs2);
        CL(true,'PANr         ',fs2);
        CL(true,'Eingetragen  ',fs2);
        CL(true,'Ergebnis     ',fs2);
        CL(true,'FixListItem  ',fs2);
        CL(true,'VarListItem  ',fs2);
        CL(true,'WerListItem  ',fs2);
        CL(true,'Wert         ',fs2);
        CL(true,'MinWertGruen ',fs2);
        CL(true,'MaxWertGruen ',fs2);
        CL(true,'MinWertGelb  ',fs2);
        CL(true,'MaxWertGelb  ',fs2);
        CL(true,'MaxWertNn    ',fs2);
        CL(true,'MaxWertNb    ',fs2);
        CL(true,'Einheit      ',fs2);
        CL(true,'dp           ',fs2);
        CL(true,'EingetragenB  ',fs2);
        CL(false,'Altern.Methode',fs2);
        //
        //Aktuellen Monat
        st:='';
        mj:=0;
        PruefVz.FirstStr(st,sn,found);
        //Trace('verarbeite aktuelles Archiv');
        while found do
          begin
            LoadPruef(sn,PrSatz);
            With PrSatz do
              if PiDat > 0
                then
                  begin
                    CL(true,GetPiKey(PIDat,PILfd),fs1);
                    CL(true,DatumStri(PiDat),fs1);
                    CL(true,Stri(PiLfd),fs1);
                    CL(true,Stri(ULfd),fs1);
                    CL(true,DatumStri(PbDat),fs1);
                    CL(true,Stri(PbLfd),fs1);
                    CL(true,Stri(PbKorrNr),fs1);
                    CL(true,Stri(PaNr),fs1);
                    CL(true,Stri(Analyseart),fs1);
                    CL(true,Stri(UnterschriftNr),fs1);
                    CL(true,Stri(Status),fs1);
                    CL(true,Stri(GesamtErgebnis),fs1);
                    CL(true,Stri(Akkreditiert),fs1);
                    CL(true,Stri(Unterauftrag),fs1);
                    CL(true,Stri(UnterauftragWer),fs1);
                    CL(true,Stri(Beginn.Wer),fs1);
                    CL(true,DatumStri(Beginn.Dat),fs1);
                    CL(true,ZeitStri(Beginn.Zeit),fs1);
                    CL(true,Stri(Ende.Wer),fs1);
                    CL(true,DatumStri(Ende.Dat),fs1);
                    CL(true,ZeitStri(Ende.Zeit),fs1);
                    GetStr(sh, Beurteilung, SizeOf(Beurteilung));
                    CL(true,sh,fs1);
                    CL(true,DatumStri(AbschlussDat),fs1);
                    CL(true,Stri(ErfassKz),fs1);
                    CL(true,KundenAuftrag ,fs1);
                    CL(true,DatumStri(VersDatum),fs1);
                    CL(true,Stri(ErgebnisTextNrArr[1]),fs1);
                    CL(true,Stri(ErgebnisTextNrArr[2]),fs1);
                    CL(true,Stri(ErgebnisTextNrArr[3]),fs1);
                    CL(true,Stri(ErgebnisTextNrArr[4]),fs1);
                    CL(true,Stri(ErgebnisTextNrArr[5]),fs1);
                    GetStr(sh, Historie, SizeOf(Historie));
                    CL(true,sh,fs1);
                    CL(True,cxPB+GetPiKey(PBDat,PBLfd),fs1);
                    CL(True,GiveMonatStr(mj),fs1);
                    CL(True,stri(sn),fs1);
                    //XF 28.08.2014 Beginn
                    CL(True,stri(PBGenehmigung.Genehmigt),fs1);
                    CL(True,stri(PBGenehmigung.Wer),fs1);
                    CL(True,DatumStri(PBGenehmigung.Dat),fs1);
                    CL(True,ZeitStri(PBGenehmigung.Zeit),fs1);
                    CL(True,stri(PiInLabor.Status),fs1);
                    CL(True,stri(PiInLabor.WerIn),fs1);
                    CL(True,DatumStri(PiInLabor.DatIn),fs1);
                    CL(True,ZeitStri(PiInLabor.ZeitIn),fs1);
                    CL(True,stri(PiInLabor.WerAus),fs1);
                    CL(True,DatumStri(PiInLabor.DatAus),fs1);
                    //XF 28.08.2014 Ende
                    // MS 08.10.2020
                    CL(true,ZeitStri(PiInLabor.ZeitAus),fs1);
                    CL(false,stri(POA),fs1);

                    snpi:=ProbPiVz.ReadStr(GetPiKey(PIDat,PILfd));
                    ReadDatenSatz(fProben,snpi,PiSatz);
                    Getanalyseart(PiSatz.PruefAuftrag[ULfd].Art,AnSatz);
                    Anzahlwerte:=Ansatz.AnzahlWerte;

                    for I := 1 to Anzahlwerte do
                      begin
                        if ((Messwert[I].FixListItem > 0) or
                           (Messwert[I].VarListItem > 0) or
                           (BestGrenzen[I].Eingetragen = 27) or
                           (Messwert[I].Eingetragen > 0) or
                           (Messwert[I].Wert > 0) or
                           (Length(Strip(BestGrenzen[I].Einheit)) > 0))
                          then
                            begin
                              CL(true,GetPiKey(PIDat,PILfd),fs2);
                              CL(true,Stri(ULfd),fs2);
                              CL(true,Stri(I),fs2);
                              CL(true,Stri(PANr),fs2);
                              CL(true,Stri(Messwert[I].Eingetragen),fs2);
                              CL(true,Stri(Messwert[I].Ergebnis),fs2);
                              CL(true,Stri(Messwert[I].FixListItem),fs2);
                              CL(true,Stri(Messwert[I].VarListItem),fs2);
                              CL(true,Stri(Messwert[I].WerListItem),fs2);
                              CL(true,Strr(Messwert[I].Wert),fs2);
                              CL(true,Strr(BestGrenzen[I].MinWertGruen),fs2);
                              CL(true,Strr(BestGrenzen[I].MaxWertGruen),fs2);
                              CL(true,Strr(BestGrenzen[I].MinWertGelb),fs2);
                              CL(true,Strr(BestGrenzen[I].MaxWertGelb),fs2);
                              CL(true,Strr(BestGrenzen[I].MaxWertNn),fs2);
                              CL(true,Strr(BestGrenzen[I].MaxWertNb),fs2);
                              CL(true,BestGrenzen[I].Einheit,fs2);
                              CL(true,Stri(BestGrenzen[I].dp),fs2);
                              CL(true,Stri(BestGrenzen[I].Eingetragen),fs2);
                              CL(false,Stri(Messwert[I].EnAltMeth),fs2);          //MD 06.11.2012
                            end;
                      end;
                  end;
            PruefVz.NextStr(st,sn,found);
          end;
      finally
        if Assigned(fs1) then
          fs1.Free;
        if Assigned(fs2) then
          fs2.Free;
      end;

    end;
// Ende ExportPruef

    procedure ExportAna(var fs1, fs2: TFilestream);
    var fn: string;
        AnSatz:AnalyseType;
        sh: astring;
        sn, i, nr: integer;
        found: boolean;
    begin
      fn:=NormDirVz+OutputFolder+'DEFANALY.CSV';
      try
        fs1:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs1:=nil;
      end;
      if fs1=nil then Exit;
      //Kopf der Datei
      CL(true,'Nummer        ',fs1);
      CL(true,'AnzahlWerte   ',fs1);
      CL(true,'Oberbegriff   ',fs1);
      CL(true,'Kurztext      ',fs1);
      CL(true,'Aenderungsdat ',fs1);
      CL(true,'LangtextD     ',fs1);
      CL(true,'LangtextE     ',fs1);
      CL(true,'VkPreis0      ',fs1);
      CL(true,'VkPreis1      ',fs1);
      CL(true,'VkPreis2      ',fs1);
      CL(true,'VkPreis3      ',fs1);
      CL(true,'VkPreis4      ',fs1);
      CL(true,'VkPreis5      ',fs1);
      CL(true,'VkPreis6      ',fs1);
      CL(true,'VkPreis7      ',fs1);
      CL(true,'VkPreis8      ',fs1);
      CL(true,'VkPreis9      ',fs1);
      CL(true,'WerteDarstellung ',fs1);
      CL(true,'ErgebnisDarstellung ',fs1);
      CL(true,'Deaktiviert   ',fs1);
      CL(true,'Ruecksprache  ',fs1);
      CL(true,'NurEingetrageneWerte ',fs1);
      CL(true,'AutoSortWert  ',fs1);
      CL(true,'ProbenscheinMitSollwert ',fs1);
      CL(true,'UntersuchungsDauer ',fs1);
      CL(true,'Unterauftrag  ',fs1);
      CL(true,'Akkreditiert  ',fs1);
      CL(true,'ProbenMenge   ',fs1);
      CL(true,'WerteDatei    ',fs1);
      CL(true,'AdditionalInfo',fs1);
      CL(true,'LaborGruppe   ',fs1);
      CL(true,'GueltigAb     ',fs1);
      CL(true,'PreislisteSel ',fs1);
      CL(true,'MaxRabatt     ',fs1);
      CL(true,'Kostenstelle1',fs1);
      CL(true,'Anteil1',fs1);
      CL(true,'Kostenstelle2',fs1);
      CL(true,'Anteil2',fs1);
      CL(true,'Kostenstelle3',fs1);
      CL(true,'Anteil3',fs1);
      CL(true,'Kostenstelle4',fs1);
      CL(true,'Anteil4',fs1);
      CL(true,'Kostenstelle5',fs1);
      CL(true,'Anteil5',fs1);
      CL(true,'Unterauftragnehmer ',fs1);
      CL(true,'Einwaage      ',fs1);
      CL(true,'Notizen       ',fs1);
      CL(true,'StrukturKey0  ',fs1);
      CL(true,'StrukturKey1  ',fs1);
      CL(true,'StrukturKey2  ',fs1);
      CL(true,'StrukturKey3  ',fs1);
      CL(true,'StrukturKey4  ',fs1);
      CL(true,'AlteNummer    ',fs1);
      CL(true,'DauerTage     ',fs1);
      CL(true,'StdUAuftrNehmer ',fs1);
      CL(true,'NeuDat        ',fs1);
      CL(true,'NeuWer        ',fs1);
      CL(true,'AenderungWer  ',fs1);
      CL(true, 'BG_nicht_auf_AB',fs1);
      CL(true, 'Rabatt_neu        ',fs1);                                       //MD 28.08.2012
      CL(false,'DauerTageMin   ',fs1);                                          //XF 28.08.2012

      fn:=NormDirVz+OutputFolder+'DEFANALY_TEIL.CSV';
      try
        fs2:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs2:=nil;
      end;
      if fs2=nil then Exit;
      CL(true,'Nummer ',fs2);
      CL(true,'ParaInd',fs2);
      CL(true,'BezeichnungD ',fs2);
      CL(true,'BezeichnungE ',fs2);
      CL(true,'MinWertGruenV ',fs2);
      CL(true,'MaxWertGruenV ',fs2);
      CL(true,'MinWertGelbV ',fs2);
      CL(true,'MaxWertGelbV ',fs2);
      CL(true,'MaxWertNnV ',fs2);
      CL(true,'MaxWertNbV ',fs2);
      CL(true,'EinheitV   ',fs2);
      CL(true,'MethodeNr ',fs2);
      CL(true,'FixListeNr ',fs2);
      CL(true,'VarListeNr ',fs2);
      CL(true,'WerListeNr ',fs2);
      CL(true,'Formel    ',fs2);
      CL(true,'NdTextD   ',fs2);
      CL(true,'dpV        ',fs2);
      CL(true,'Alt_MethodeNr',fs2);                                             //MD 06.11.2012
      CL(false,'IsBerechnet',fs2);                                              //XF 26.09.2017

      AnalyseVz.Firstint(nr,sn,found);
      while found do
        begin
          LoadAnalyseart(sn,AnSatz);
          With AnSatz do
            if Nummer > 0
              then
                begin
                  CL(true,Stri(Nummer),fs1);
                  CL(true,Stri(AnzahlWerte),fs1);
                  CL(true,Oberbegriff,fs1);
                  CL(true,Kurztext,fs1);
                  CL(true,DateTimeToStr(Aenderungsdat),fs1);
                  CL(true,LangtextD,fs1);
                  CL(true,LangtextE,fs1);
                  CL(true,Strr(VkPreis[1]),fs1);
                  CL(true,Rdm(VkPreis[2]),fs1);
                  CL(true,Rdm(VkPreis[3]),fs1);
                  CL(true,Rdm(VkPreis[4]),fs1);
                  CL(true,Rdm(VkPreis[5]),fs1);
                  CL(true,Rdm(VkPreis[6]),fs1);
                  CL(true,Rdm(VkPreis[7]),fs1);
                  CL(true,Rdm(VkPreis[8]),fs1);
                  CL(true,Rdm(VkPreis[9]),fs1);
                  CL(true,Rdm(VkPreis[10]),fs1);
                  CL(true,Stri(WerteDarstellung),fs1);
                  CL(true,Stri(ErgebnisDarstellung),fs1);
                  CL(true,Stri(Deaktiviert and 1),fs1);
                  CL(true,Stri(Deaktiviert and 2),fs1);
                  CL(true,Stri(NurEingetrageneWerte),fs1);
                  CL(true,Stri(AutoSortWert),fs1);
                  CL(true,Stri(ProbenscheinMitSollwert),fs1);
                  CL(true,Stri(UntersuchungsDauer),fs1);
                  CL(true,Stri(Unterauftrag),fs1);
                  CL(true,Stri(Akkreditiert),fs1);
                  CL(true,Stri(ProbenMenge),fs1);
                  CL(true,Stri(WerteDatei),fs1);
                  CL(true,Stri(AdditionalInfo),fs1);
                  CL(true,Stri(LaborGruppe),fs1);
                  CL(true,DatumStri(GueltigAb),fs1);
                  CL(true,PreislisteSel,fs1);
                  CL(true,Stri(MaxRabatt),fs1);
                  CL(true,Stri(Kostenstellen5[1].Kostenstelle),fs1);
                  CL(true,Stri(Kostenstellen5[1].Anteil),fs1);
                  CL(true,Stri(Kostenstellen5[2].Kostenstelle),fs1);
                  CL(true,Stri(Kostenstellen5[2].Anteil),fs1);
                  CL(true,Stri(Kostenstellen5[3].Kostenstelle),fs1);
                  CL(true,Stri(Kostenstellen5[3].Anteil),fs1);
                  CL(true,Stri(Kostenstellen5[4].Kostenstelle),fs1);
                  CL(true,Stri(Kostenstellen5[4].Anteil),fs1);
                  CL(true,Stri(Kostenstellen5[5].Kostenstelle),fs1);
                  CL(true,Stri(Kostenstellen5[5].Anteil),fs1);
                  CL(true,Unterauftragnehmer,fs1);
                  GetStr(sh,Einwaage,sizeOf(Einwaage));
                  CL(true,sh,fs1);
                  GetStr(sh,Notizen,sizeOf(Notizen));
                  CL(true,sh,fs1);
                  CL(true,DecodeStruktur(StrukturKey[1], True),fs1);
                  CL(true,DecodeStruktur(StrukturKey[2], True),fs1);
                  CL(true,DecodeStruktur(StrukturKey[3], True),fs1);
                  CL(true,DecodeStruktur(StrukturKey[4], True),fs1);
                  CL(true,DecodeStruktur(StrukturKey[5], True),fs1);
                  CL(true,Stri(AlteNummer),fs1);
                  CL(true,Stri(DauerTage),fs1);
                  CL(true,Stri(StdUAuftrNehmer),fs1);
                  CL(true,DateTimeToStr(NeuDat),fs1);
                  CL(true,NeuWer,fs1);
                  CL(true,AenderungWer,fs1);
                  CL(true,Stri(BGnichtaufAB),fs1);
                  CL(true,Strr(MaxRabatt_),fs1);                                //MD 28.08.2012
                  CL(False,Stri(DauerTageMin),fs1);                             //XF 28.08.2014

                  for I := 1 to AnzahlWerte do
                    begin
                      CL(true,Stri(Nummer),fs2);
                      CL(true,Stri(I),fs2);
                      CL(true,Teil[i].BezeichnungD,fs2);
                      CL(true,Teil[i].BezeichnungE,fs2);
                      CL(true,Strr(Teil[i].MinWertGruenV),fs2);
                      CL(true,Strr(Teil[i].MaxWertGruenV),fs2);
                      CL(true,Strr(Teil[i].MinWertGelbV),fs2);
                      CL(true,Strr(Teil[i].MaxWertGelbV ),fs2);
                      CL(true,Strr(Teil[i].MaxWertNnV),fs2);
                      CL(true,Strr(Teil[i].MaxWertNbV),fs2);
                      CL(true,Teil[i].EinheitV,fs2);
                      CL(true,Stri(Teil[i].MethodeNr),fs2);
                      CL(true,Stri(Teil[i].FixListeNr),fs2);
                      CL(true,Stri(Teil[i].VarListeNr),fs2);
                      CL(true,Stri(Teil[i].WerListeNr),fs2);
                      CL(true,Teil[i].Formel,fs2);
                      CL(true,Teil[i].NdTextD,fs2);
                      CL(true,Stri(Teil[i].dpV),fs2);
                      CL(true,Stri(Teil[i].AltMethodeNr),fs2);                  //MD 06.11.2012
                      CL(false,Stri(Teil[i].IsBerechnet),fs2);                  //XF 26.09.2017
                    end;
                end;
          AnalyseVz.NextInt(nr,sn,found);
        end;
      fs1.free;
      fs2.free;
    end;
//Ende ExportAna

    procedure ExportKunden(var fs1, fs2, fs4: TFilestream);
    var fn: string;
        KuSatz:KundenType;
        sh: astring;
        sn, i, nr: integer;
        found: boolean;
    begin
      fn:=NormDirVz+OutputFolder+'KUNDEN.CSV';
      try
        fs1:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs1:=nil;
      end;
      if fs1=nil
      then Exit;

      //Kopf der Datei
      CL(true,'Nummer     ',fs1);
      CL(true,'Kategorie_ ',fs1);
      CL(true,'LKuerzel   ',fs1);
      CL(true,'Firma      ',fs1);
      CL(true,'Zusatz1    ',fs1);
      CL(true,'LStrasse   ',fs1);
      CL(true,'LandKz     ',fs1);
      CL(true,'Plz        ',fs1);
      CL(true,'Ort        ',fs1);
      CL(true,'Postfach   ',fs1);
      CL(true,'PostfachPlz',fs1);
      CL(true,'Telefon    ',fs1);
      CL(true,'Telefax    ',fs1);
      CL(true,'eMail      ',fs1);
      CL(true,'AB_eMail   ',fs1);
      CL(true,'RG_eMail   ',fs1);
      CL(true,'Lieferadresse_Firma      ',fs1);
      CL(true,'Lieferadresse_Zusatz     ',fs1);
      CL(true,'Lieferadresse_Strasse    ',fs1);
      CL(true,'Lieferadresse_LandKz     ',fs1);
      CL(true,'Lieferadresse_Plz        ',fs1);
      CL(true,'Lieferadresse_Ort        ',fs1);
      CL(true,'Rechnungadresse_Firma      ',fs1);
      CL(true,'Rechnungadresse_Zusatz     ',fs1);
      CL(true,'Rechnungadresse_Strasse    ',fs1);
      CL(true,'Rechnungadresse_LandKz     ',fs1);
      CL(true,'Rechnungadresse_Plz        ',fs1);
      CL(true,'Rechnungadresse_Ort        ',fs1);
      CL(true,'Berichtadresse_Firma      ',fs1);
      CL(true,'Berichtadresse_Zusatz     ',fs1);
      CL(true,'Berichtadresse_Strasse    ',fs1);
      CL(true,'Berichtadresse_LandKz     ',fs1);
      CL(true,'Berichtadresse_Plz        ',fs1);
      CL(true,'Berichtadresse_Ort        ',fs1);
      CL(true,'Aenderungsdat ',fs1);
      CL(true,'Konto      ',fs1);
      CL(true,'BLZ        ',fs1);
      CL(true,'Bankname   ',fs1);
      CL(true,'Formular   ',fs1);
      CL(true,'Katalog    ',fs1);
      CL(true,'Brief      ',fs1);
      CL(true,'Valoo      ',fs1);
      CL(true,'Version    ',fs1);
      CL(true,'BinKuLiNralt ',fs1);
      CL(true,'PharmaFlag ',fs1);
      CL(true,'Mailing1   ',fs1);
      CL(true,'Mailing2   ',fs1);
      CL(true,'MailDat1   ',fs1);
      CL(true,'MailDat2   ',fs1);
      CL(true,'Aktion     ',fs1);
      CL(true,'Sonstiges  ',fs1);
      CL(true,'Notizen    ',fs1);
      CL(true,'Sonderkz1  ',fs1);
      CL(true,'Sonderkz2  ',fs1);
      CL(true,'Sprache    ',fs1);
      CL(true,'Internet   ',fs1);
      CL(true,'PreisKategorie ',fs1);
      CL(true,'Sperrflag  ',fs1);
      CL(true,'Mwstkz     ',fs1);
      // Statt RabattProzent_Alt wird RechnungUSD exportiert.
      // Der Spaltentitel darf aber nicht geändert werden.
      CL(true,'RabattProzent_Alt ',fs1);
      CL(true,'SkontoTage ',fs1);
      CL(true,'SkontoProzent ',fs1);
      CL(true,'NettoTage  ',fs1);
      CL(true,'Land       ',fs1);
      CL(true,'RgLand     ',fs1);
      CL(true,'BeLand     ',fs1);
      CL(true,'LiLand     ',fs1);
      CL(true,'UmstId     ',fs1);
      CL(true,'FaktuNotizen ',fs1);
      CL(true,'PruefberichtNotizen ',fs1);
      CL(true,'ProbeneingangNotizen ',fs1);
      CL(true,'BinKuLiNr  ',fs1);
      CL(true,'Zusatz2    ',fs1);
      CL(true,'Deaktiviert',fs1);
      CL(true,'PollenInfoDatum ',fs1);
      CL(true,'PBstempeln   ',fs1);
      CL(true,'KKuerzel     ',fs1);
      CL(true,'KStrasse     ',fs1);
      CL(true,'BerichtPdfEmail ',fs1);
      CL(true,'PbPdfStattPi ',fs1);
      CL(true,'UmstIdAltern ',fs1);
      CL(true,'LetztesAusgabeDatum ',fs1);
      CL(true,'Vermittler   ',fs1);
      CL(true,'KeinAi       ',fs1);
      CL(true,'FaktuNotizen2',fs1);
      CL(true,'PaNotizen    ',fs1);
      CL(true,'Partner    ',fs1);
      CL(true,'ProbLagerZeit',fs1);
      CL(true,'FTPVerzeichnis',fs1);                                            //MD 03.09.2013
      CL(true,'PIistPAKz',fs1);                                                 //XF 28.08.2014
      CL(true,'RabattProzent_Neu',fs1);                                         //XF 28.08.2014
      CL(true,'KundeInformiert',fs1);                                           //XF 28.08.2014
      CL(true,'InterCompanyKz',fs1);                                            //XF 28.08.2014
      CL(true,'CreatedByUser',fs1);                                             //XF 11.08.2016
      CL(true,'CreatedOnDate',fs1);                                             //XF 11.08.2016
      CL(true,'UpdatedByUser',fs1);                                             //XF 11.08.2016
      CL(true,'UpdatedOnDate',fs1);                                             //XF 11.08.2016
      CL(true,'FibuKundenNummer',fs1);                                          //XF 11.08.2016
      CL(true,'DruckPBNichtNotig',fs1);                                         //XF 27.01.2017
      CL(true,'Rechnungszeit',fs1);                                             //XF 27.01.2017
      CL(true,'FixParaPreisNr',fs1);                                            //MS 08.11.2021
      CL(false,'KeineGedruckteRg',fs1);                                         //MS 03.05.2022

      fn:=NormDirVz+OutputFolder+'KUNDEN_ANSP.CSV';
      try
        fs2:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs2:=nil;
      end;

      if fs2=nil
      then Exit;

      CL(true,'KuNr',fs2);
      CL(true,'Ansp_Ind',fs2);
      CL(true,'Anrede  ',fs2);
      CL(true,'Titel   ',fs2);
      CL(true,'Vorname ',fs2);
      CL(true,'Name    ',fs2);
      CL(true,'Telefon ',fs2);
      CL(true,'Telefax ',fs2);
      CL(true,'Handy   ',fs2);
      CL(true,'eMail   ',fs2);
      CL(true,'Briefanrede ',fs2);
      CL(false,'Notiz ',fs2);
//MD 24.09.2012 Beginn
{
      fn:=NormDirVz+'EXPORT\KUNDEN_ISDN.CSV';
      try
       fs3:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs3:=nil;
      end;
      if fs3=nil then Exit;
      CL(true,'KuNr',fs3);
      CL(true,'Isdn_Ind',fs3);
      CL(true,'IsdnNummer ',fs3);
      CL(false,'AnsprechZ  ',fs3);
}
//MD 24.09.2012 Ende

      fn:=NormDirVz+OutputFolder+'KUNDEN_ANALY.CSV';
      try
        fs4:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs4:=nil;
      end;

      if fs4=nil
      then Exit;

      CL(true,'KuNr',fs4);
      CL(true,'Ana_Ind',fs4);
      CL(true,'ANummer',fs4);
      CL(false,'LNummer',fs4);


      KundenNrVz.Firstint(nr,sn,found);
      while found do
        begin
          LoadKunde(sn,KuSatz);
          With KuSatz do
            if Nummer > 0
              then
                begin
                  CL(true,Stri(Nummer),fs1);
                  CL(true,Stri(Kategorie_),fs1);
                  CL(true,LKuerzel,fs1);
                  CL(true,Firma,fs1);
                  CL(true,Zusatz1,fs1);
                  CL(true,LStrasse,fs1);
                  CL(true,LandKz,fs1);
                  CL(true,Plz,fs1);
                  CL(true,Ort,fs1);
                  CL(true,Postfach,fs1);
                  CL(true,PostfachPlz,fs1);
                  CL(true,Telefon,fs1);
                  CL(true,Telefax,fs1);
                  CL(true,eMail,fs1);
                  CL(true,ABeMail,fs1);
                  CL(true,RGeMail,fs1);
                  CL(true,Lieferadresse.Firma,fs1);
                  CL(true,Lieferadresse.Zusatz,fs1);
                  CL(true,Lieferadresse.Strasse,fs1);
                  CL(true,Lieferadresse.LandKz,fs1);
                  CL(true,Lieferadresse.Plz,fs1);
                  CL(true,Lieferadresse.Ort,fs1);
                  CL(true,Rechnungadresse.Firma,fs1);
                  CL(true,Rechnungadresse.Zusatz,fs1);
                  CL(true,Rechnungadresse.Strasse,fs1);
                  CL(true,Rechnungadresse.LandKz,fs1);
                  CL(true,Rechnungadresse.Plz,fs1);
                  CL(true,Rechnungadresse.Ort,fs1);
                  CL(true,Berichtadresse.Firma,fs1);
                  CL(true,Berichtadresse.Zusatz,fs1);
                  CL(true,Berichtadresse.Strasse,fs1);
                  CL(true,Berichtadresse.LandKz,fs1);
                  CL(true,Berichtadresse.Plz,fs1);
                  CL(true,Berichtadresse.Ort,fs1);
                  CL(true,DateTimeToStr(Aenderungsdat),fs1);
                  CL(true,Konto,fs1);
                  CL(true,BLZ,fs1);
                  CL(true,Bankname,fs1);
                  CL(true,Stri(Formular),fs1);
                  CL(true,Stri(Katalog),fs1);
                  CL(true,Stri(Brief),fs1);
                  CL(true,Stri(Valoo),fs1);
                  CL(true,Version,fs1);
                  CL(true,Stri(BinKuLiNralt),fs1);
                  CL(true,Stri(PharmaFlag),fs1);
                  CL(true,Stri(Mailing1),fs1);
                  CL(true,Stri(Mailing2),fs1);
                  CL(true,DatumStri(MailDat1),fs1);
                  CL(true,DatumStri(MailDat2),fs1);
                  CL(true,DatumStri(Aktion),fs1);
                  GetStr(sh,Sonstiges,SizeOf(Sonstiges));
                  CL(true,sh,fs1);
                  GetStr(sh,Notizen,SizeOf(Notizen));
                  CL(true,sh,fs1);
                  CL(true,Stri(Sonderkz1),fs1);
                  CL(true,Stri(Sonderkz2),fs1);
                  CL(true,Stri(Sprache),fs1);
                  CL(true,Internet,fs1);
                  CL(true,Stri(PreisKategorie),fs1);
                  CL(true,Stri(Sperrflag),fs1);
                  CL(true,Stri(Mwstkz),fs1);
                  // MS 13.03.2018 Beginn
                  //CL(true,Stri(RabattProzent_Alt),fs1);
                  CL(true,Stri(RechnungUSD),fs1);
                  // MS 13.03.2018 End
                  CL(true,Stri(SkontoTage),fs1);
                  CL(true,Stri(SkontoProzent),fs1);
                  CL(true,Stri(NettoTage),fs1);
                  CL(true,LandausLandkz(LandKz, True),fs1);                     //MD 03.12.2013
                  CL(true,RgLand,fs1);
                  CL(true,BeLand,fs1);
                  CL(true,LiLand,fs1);
                  CL(true,UmstId,fs1);
                  GetStr(sh,FaktuNotizen,SizeOf(FaktuNotizen));
                  CL(true,sh,fs1);
                  GetStr(sh,PruefberichtNotizen,SizeOf(PruefberichtNotizen));
                  CL(true,sh,fs1);
                  GetStr(sh,ProbeneingangNotizen,SizeOf(ProbeneingangNotizen));
                  CL(true,sh,fs1);
                  CL(true,BinKuLiNr,fs1);
                  CL(true,Zusatz2,fs1);
                  CL(true,Stri(Deaktiviert),fs1);
                  CL(true,DatumStri(PollenInfoDatum),fs1);
                  CL(true,Stri(PBstempeln),fs1);
                  CL(true,KKuerzel,fs1);
                  CL(true,KStrasse,fs1);
                  GetStr(sh,BerichtPdfEmail,SizeOf(BerichtPdfEmail));
                  CL(true,sh,fs1);
                  CL(true,Stri(PbPdfStattPi),fs1);
                  CL(true,UmstIdAltern,fs1);
                  CL(true,DatumStri(LetztesAusgabeDatum),fs1);
                  CL(true,Stri(Vermittler),fs1);
                  CL(true,Stri(KeinAi),fs1);
                  GetStr(sh,FaktuNotizen2,SizeOf(FaktuNotizen2));
                  CL(true,sh,fs1);
                  GetStr(sh,PaNotizen,SizeOf(PaNotizen));
                  CL(true,sh,fs1);
                  CL(true,Stri(Partner),fs1);
                  CL(true,Stri(ProbLagerZeit),fs1);
                  CL(true,Strip(FTPVerz),fs1);                                  //MD 03.09.2013
                  CL(true,Stri(PIistPAKz), fs1);                                //XF 28.08.2014
                  CL(true,Strr(RabattProzent_Neu), fs1);                        //XF 28.08.2014
                  CL(true,KundeInformiert, fs1);                                //XF 28.08.2014
                  CL(true,Stri(InterCompanyKz),fs1);                            //XF 28.08.2014
                  CL(true,Stri(CreateUser),fs1);                                //XF 11.08.2016
                  CL(true,DatumStri(CreateDate),fs1);                           //XF 11.08.2016
                  CL(true,Stri(UpdateUser),fs1);                                //XF 11.08.2016
                  CL(true,DatumStri(UpdateDate),fs1);                           //XF 11.08.2016
                  CL(true,Stri(FibuKuNr),fs1);                                  //XF 11.08.2016

                  //XF 23.01.2016 Begin
                  if (RechZeit_u_koPBn > 4) then
                  begin
                    CL(true,'1',fs1);
                    CL(true,Stri((RechZeit_u_koPBn-5)),fs1);
                  end
                  else
                  begin
                    CL(true,'0',fs1);
                    CL(true,Stri(RechZeit_u_koPBn),fs1);
                  end;
                  //XF 23.01.2016 Ende

                  //MS 08.11.2021
                  CL(true,Stri(FixParaPreisNr),fs1);
                  //MS 03.05.2022
                  CL(false,Stri(Integer(KeineGedruckteRg)),fs1);


                  for I := 1 to 10 do
                    begin
                      if Length(Strip(Ansprechpartner[I].Name)) > 0
                        then
                          begin
                            CL(true,Stri(Nummer),fs2);
                            CL(true,Stri(I),fs2);
                            CL(true,Ansprechpartner[I].Anrede,fs2);
                            CL(true,Ansprechpartner[I].Titel,fs2);
                            CL(true,Ansprechpartner[I].Vorname,fs2);
                            CL(true,Ansprechpartner[I].Name,fs2);
                            CL(true,Ansprechpartner[I].Telefon,fs2);
                            CL(true,Ansprechpartner[I].Telefax,fs2);
                            CL(true,Ansprechpartner[I].Handy,fs2);
                            CL(true,Ansprechpartner[I].eMail,fs2);
                            CL(true,Ansprechpartner[I].Briefanrede,fs2);
                            GetStr(sh,Ansprechpartner[I].Notiz,SizeOf(Ansprechpartner[I].Notiz));
                            CL(false,sh,fs2);
                          end;
                    end;
//MD 24.09.2012 Beginn
{                  for I := 1 to 10 do
                    begin
                      if Length(Strip(ISDNZugriff[I].IsdnNummer)) > 0
                        then
                          begin
                            CL(true,Stri(Nummer),fs3);
                            CL(true,Stri(I),fs3);
                            CL(true,ISDNZugriff[I].IsdnNummer,fs3);
                            CL(false,Stri(ISDNZugriff[I].AnsprechZ),fs3);
                          end;
                    end;
}
//MD 24.09.2012 Ende
                  for I := 1 to 10 do
                    begin
                      if AnaUnterAuftr[I].ANummer > 0
                        then
                          begin
                            CL(true,Stri(Nummer),fs4);
                            CL(true,Stri(I),fs4);
                            CL(true,Stri(AnaUnterAuftr[I].ANummer),fs4);
                            CL(false,Stri(AnaUnterAuftr[I].LNummer),fs4);
                          end;
                    end;
                end;
          KundenNrVz.NextInt(nr,sn,found);
        end;
      fs1.free;
      fs2.free;
//      fs3.free;
      fs4.free;
    end;
//Ende ExportKunden

    procedure ExportLieferanten(var fs1, fs2: TFilestream);
    var fn: string;
        KuSatz:KundenType;
        sh: astring;
        sn, i, nr: integer;
        found: boolean;
    begin
      fn:=NormDirVz+OutputFolder+'LIEFERANTEN.CSV';
      try
        fs1:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs1:=nil;
      end;
      if fs1=nil then Exit;
      //Kopf der Datei
      CL(true,'Nummer     ',fs1);
      CL(true,'Kategorie_ ',fs1);
      CL(true,'LKuerzel   ',fs1);
      CL(true,'Firma      ',fs1);
      CL(true,'Zusatz1    ',fs1);
      CL(true,'LStrasse   ',fs1);
      CL(true,'LandKz     ',fs1);
      CL(true,'Plz        ',fs1);
      CL(true,'Ort        ',fs1);
      CL(true,'Postfach   ',fs1);
      CL(true,'PostfachPlz',fs1);
      CL(true,'Telefon    ',fs1);
      CL(true,'Telefax    ',fs1);
      CL(true,'eMail      ',fs1);
      CL(true,'Lieferadresse_Firma      ',fs1);
      CL(true,'Lieferadresse_Zusatz     ',fs1);
      CL(true,'Lieferadresse_Strasse    ',fs1);
      CL(true,'Lieferadresse_LandKz     ',fs1);
      CL(true,'Lieferadresse_Plz        ',fs1);
      CL(true,'Lieferadresse_Ort        ',fs1);
      CL(true,'Rechnungadresse_Firma      ',fs1);
      CL(true,'Rechnungadresse_Zusatz     ',fs1);
      CL(true,'Rechnungadresse_Strasse    ',fs1);
      CL(true,'Rechnungadresse_LandKz     ',fs1);
      CL(true,'Rechnungadresse_Plz        ',fs1);
      CL(true,'Rechnungadresse_Ort        ',fs1);
      CL(true,'Berichtadresse_Firma      ',fs1);
      CL(true,'Berichtadresse_Zusatz     ',fs1);
      CL(true,'Berichtadresse_Strasse    ',fs1);
      CL(true,'Berichtadresse_LandKz     ',fs1);
      CL(true,'Berichtadresse_Plz        ',fs1);
      CL(true,'Berichtadresse_Ort        ',fs1);
      CL(true,'Aenderungsdat ',fs1);
      CL(true,'Konto      ',fs1);
      CL(true,'BLZ        ',fs1);
      CL(true,'Bankname   ',fs1);
      CL(true,'Formular   ',fs1);
      CL(true,'Katalog    ',fs1);
      CL(true,'Brief      ',fs1);
      CL(true,'Valoo      ',fs1);
      CL(true,'Version    ',fs1);
      CL(true,'BinKuLiNralt ',fs1);
      CL(true,'PharmaFlag ',fs1);
      CL(true,'Mailing1   ',fs1);
      CL(true,'Mailing2   ',fs1);
      CL(true,'MailDat1   ',fs1);
      CL(true,'MailDat2   ',fs1);
      CL(true,'Aktion     ',fs1);
      CL(true,'Sonstiges  ',fs1);
      CL(true,'Notizen    ',fs1);
      CL(true,'Sonderkz1  ',fs1);
      CL(true,'Sonderkz2  ',fs1);
      CL(true,'Sprache    ',fs1);
      CL(true,'Internet   ',fs1);
      CL(true,'PreisKategorie ',fs1);
      CL(true,'Sperrflag  ',fs1);
      CL(true,'Mwstkz     ',fs1);
      // Statt RabattProzent wird RechnungUSD exportiert.
      // Der Spaltentitel darf aber nicht geändert werden.
      CL(true,'RabattProzent ',fs1);
      CL(true,'SkontoTage ',fs1);
      CL(true,'SkontoProzent ',fs1);
      CL(true,'NettoTage  ',fs1);
      CL(true,'Land       ',fs1);
      CL(true,'RgLand     ',fs1);
      CL(true,'BeLand     ',fs1);
      CL(true,'LiLand     ',fs1);
      CL(true,'UmstId     ',fs1);
      CL(true,'FaktuNotizen ',fs1);
      CL(true,'PruefberichtNotizen ',fs1);
      CL(true,'ProbeneingangNotizen ',fs1);
      CL(true,'BinKuLiNr  ',fs1);
      CL(true,'Zusatz2    ',fs1);
      CL(true,'Deaktiviert',fs1);
      CL(true,'PollenInfoDatum ',fs1);
      CL(true,'PBstempeln   ',fs1);
      CL(true,'KKuerzel     ',fs1);
      CL(true,'KStrasse     ',fs1);
      CL(true,'BerichtPdfEmail ',fs1);
      CL(true,'PbPdfStattPi ',fs1);
      CL(true,'UmstIdAltern ',fs1);
      CL(true,'LetztesAusgabeDatum ',fs1);
      CL(true,'Vermittler   ',fs1);
      CL(true,'KeinAi       ',fs1);
      CL(true,'FaktuNotizen2',fs1);
      CL(true,'PaNotizen    ',fs1);
      CL(true,'Partner    ',fs1);
      CL(true,'ProbLagerZeit',fs1);
      //MS 08.11.2021
      CL(true,'FixParaPreisNr',fs1);
      //MS 03.05.2022
      CL(false,'KeineGedruckteRg',fs1);


      fn:=NormDirVz+OutputFolder+'LIEFERANTEN_ANSP.CSV';
      try
        fs2:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs2:=nil;
      end;
      if fs2=nil then Exit;
      CL(true,'KuNr',fs2);
      CL(true,'Ansp_Ind',fs2);
      CL(true,'Anrede  ',fs2);
      CL(true,'Titel   ',fs2);
      CL(true,'Vorname ',fs2);
      CL(true,'Name    ',fs2);
      CL(true,'Telefon ',fs2);
      CL(true,'Telefax ',fs2);
      CL(true,'Handy   ',fs2);
      CL(true,'eMail   ',fs2);
      CL(true,'Briefanrede ',fs2);
      CL(false,'Notiz ',fs2);

//MD 24.09.2012 beginn
{
      fn:=NormDirVz+'EXPORT\LIEFERANTEN_ISDN.CSV';
      try
       fs3:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs3:=nil;
      end;
      if fs3=nil then Exit;
      CL(true,'KuNr',fs3);
      CL(true,'Isdn_Ind',fs3);
      CL(true,'IsdnNummer ',fs3);
      CL(false,'AnsprechZ  ',fs3);
}
//MD 24.09.2012 Ende

      LieferNrVz.Firstint(nr,sn,found);
      while found do
        begin
          LoadLiefer(sn,KuSatz);
          With KuSatz do
            if Nummer > 0
              then
                begin
                  CL(true,Stri(Nummer),fs1);
                  CL(true,Stri(Kategorie_),fs1);
                  CL(true,LKuerzel,fs1);
                  CL(true,Firma,fs1);
                  CL(true,Zusatz1,fs1);
                  CL(true,LStrasse,fs1);
                  CL(true,LandKz,fs1);
                  CL(true,Plz,fs1);
                  CL(true,Ort,fs1);
                  CL(true,Postfach,fs1);
                  CL(true,PostfachPlz,fs1);
                  CL(true,Telefon,fs1);
                  CL(true,Telefax,fs1);
                  CL(true,eMail,fs1);
                  CL(true,Lieferadresse.Firma,fs1);
                  CL(true,Lieferadresse.Zusatz,fs1);
                  CL(true,Lieferadresse.Strasse,fs1);
                  CL(true,Lieferadresse.LandKz,fs1);
                  CL(true,Lieferadresse.Plz,fs1);
                  CL(true,Lieferadresse.Ort,fs1);
                  CL(true,Rechnungadresse.Firma,fs1);
                  CL(true,Rechnungadresse.Zusatz,fs1);
                  CL(true,Rechnungadresse.Strasse,fs1);
                  CL(true,Rechnungadresse.LandKz,fs1);
                  CL(true,Rechnungadresse.Plz,fs1);
                  CL(true,Rechnungadresse.Ort,fs1);
                  CL(true,Berichtadresse.Firma,fs1);
                  CL(true,Berichtadresse.Zusatz,fs1);
                  CL(true,Berichtadresse.Strasse,fs1);
                  CL(true,Berichtadresse.LandKz,fs1);
                  CL(true,Berichtadresse.Plz,fs1);
                  CL(true,Berichtadresse.Ort,fs1);
                  CL(true,DateTimeToStr(Aenderungsdat),fs1);
                  CL(true,Konto,fs1);
                  CL(true,BLZ,fs1);
                  CL(true,Bankname,fs1);
                  CL(true,Stri(Formular),fs1);
                  CL(true,Stri(Katalog),fs1);
                  CL(true,Stri(Brief),fs1);
                  CL(true,Stri(Valoo),fs1);
                  CL(true,Version,fs1);
                  CL(true,Stri(BinKuLiNralt),fs1);
                  CL(true,Stri(PharmaFlag),fs1);
                  CL(true,Stri(Mailing1),fs1);
                  CL(true,Stri(Mailing2),fs1);
                  CL(true,DatumStri(MailDat1),fs1);
                  CL(true,DatumStri(MailDat2),fs1);
                  CL(true,DatumStri(Aktion),fs1);
                  GetStr(sh,Sonstiges,SizeOf(Sonstiges));
                  CL(true,sh,fs1);
                  GetStr(sh,Notizen,SizeOf(Notizen));
                  CL(true,sh,fs1);
                  CL(true,Stri(Sonderkz1),fs1);
                  CL(true,Stri(Sonderkz2),fs1);
                  CL(true,Stri(Sprache),fs1);
                  CL(true,Internet,fs1);
                  CL(true,Stri(PreisKategorie),fs1);
                  CL(true,Stri(Sperrflag),fs1);
                  CL(true,Stri(Mwstkz),fs1);
                  // MS 13.03.2018 Beginn
                  //CL(true,Stri(RabattProzent_alt),fs1);
                  CL(true,Stri(RechnungUSD),fs1);
                  // MS 13.03.2018 Ende
                  CL(true,Stri(SkontoTage),fs1);
                  CL(true,Stri(SkontoProzent),fs1);
                  CL(true,Stri(NettoTage),fs1);
                  CL(true,LandausLandkz(LandKz, True),fs1);                           //MD 03.12.2013
                  CL(true,RgLand,fs1);
                  CL(true,BeLand,fs1);
                  CL(true,LiLand,fs1);
                  CL(true,UmstId,fs1);
                  GetStr(sh,FaktuNotizen,SizeOf(FaktuNotizen));
                  CL(true,sh,fs1);
                  GetStr(sh,PruefberichtNotizen,SizeOf(PruefberichtNotizen));
                  CL(true,sh,fs1);
                  GetStr(sh,ProbeneingangNotizen,SizeOf(ProbeneingangNotizen));
                  CL(true,sh,fs1);
                  CL(true,BinKuLiNr,fs1);
                  CL(true,Zusatz2,fs1);
                  CL(true,Stri(Deaktiviert),fs1);

                  CL(true,DatumStri(PollenInfoDatum),fs1);
                  CL(true,Stri(PBstempeln),fs1);
                  CL(true,KKuerzel,fs1);
                  CL(true,KStrasse,fs1);
                  GetStr(sh,BerichtPdfEmail,SizeOf(BerichtPdfEmail));
                  CL(true,sh,fs1);
                  CL(true,Stri(PbPdfStattPi),fs1);
                  CL(true,UmstIdAltern,fs1);
                  CL(true,DatumStri(LetztesAusgabeDatum),fs1);
                  CL(true,Stri(Vermittler),fs1);
                  CL(true,Stri(KeinAi),fs1);
                  GetStr(sh,FaktuNotizen2,SizeOf(FaktuNotizen2));
                  CL(true,sh,fs1);
                  GetStr(sh,PaNotizen,SizeOf(PaNotizen));
                  CL(true,sh,fs1);
                  CL(true,Stri(Partner),fs1);
                  CL(true,Stri(ProbLagerZeit),fs1);
                  //MS 08.11.2021
                  CL(true,Stri(FixParaPreisNr),fs1);
                  //MS 03.05.2021
                  CL(false,Stri(Integer(KeineGedruckteRg)),fs1);

                  for I := 1 to 10 do
                    begin
                      if Length(Strip(Ansprechpartner[I].Name)) > 0
                        then
                          begin
                            CL(true,Stri(Nummer),fs2);
                            CL(true,Stri(I),fs2);
                            CL(true,Ansprechpartner[I].Anrede,fs2);
                            CL(true,Ansprechpartner[I].Titel,fs2);
                            CL(true,Ansprechpartner[I].Vorname,fs2);
                            CL(true,Ansprechpartner[I].Name,fs2);
                            CL(true,Ansprechpartner[I].Telefon,fs2);
                            CL(true,Ansprechpartner[I].Telefax,fs2);
                            CL(true,Ansprechpartner[I].Handy,fs2);
                            CL(true,Ansprechpartner[I].eMail,fs2);
                            CL(true,Ansprechpartner[I].Briefanrede,fs2);
                            GetStr(sh,Ansprechpartner[I].Notiz,SizeOf(Ansprechpartner[I].Notiz));
                            CL(false,sh,fs2);
                          end;
                    end;
//MD 24.09.2012 Beginn
{
                  for I := 1 to 10 do
                    begin
                      if Length(Strip(ISDNZugriff[I].IsdnNummer)) > 0
                        then
                          begin
                            CL(true,Stri(Nummer),fs3);
                            CL(true,Stri(I),fs3);
                            CL(true,ISDNZugriff[I].IsdnNummer,fs3);
                            CL(false,Stri(ISDNZugriff[I].AnsprechZ),fs3);
                          end;
                    end;
}
//MD 24.09.2012 Ende
                end;
          LieferNrVz.NextInt(nr,sn,found);
        end;
      fs1.free;
      fs2.free;
//      fs3.free;
    end;
//Ende ExportLieferanten

    procedure ExportFaktur(var fs1: TFilestream);
    var fn: string;
        FaktuSatz:FaktuType;
        sn, nr: integer;
        found: boolean;
    begin
      fn:=NormDirVz+OutputFolder+'FAKTUR.CSV';
      try
        fs1:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs1:=nil;
      end;
      if fs1=nil then Exit;
      //Kopf der Datei
      CL(true,'PaNr ',fs1);
      CL(true,'KuNr ',fs1);
      CL(true,'PiDat ',fs1);
      CL(true,'FaktuDat ',fs1);
      CL(true,'AnzahlPBs ',fs1);
      CL(true,'Endpreis ',fs1);
      CL(true,'RechNr  ',fs1);
      CL(true,'PaDat ',fs1);
      CL(true,'RechArt ',fs1);
      CL(False,'Erweiterbar ',fs1);


      FaktuVz.Firstint(nr,sn,found);
      while found do
        begin
          ReadDatenSatz(fFaktu,sn,FaktuSatz);
          With FaktuSatz do
            if PaNr > 0
              then
                begin
                  CL(true,Stri(PaNr),fs1);
                  CL(true,Stri(KuNr),fs1);
                  CL(true,DatumStri(PiDat),fs1);
                  CL(true,DatumStri(FaktuDat),fs1);
                  CL(true,Stri(AnzahlPBs),fs1);
                  CL(true,Rdm(Endpreis),fs1);
                  CL(true,Stri(RechNr),fs1);
                  CL(true,DatumStri(PaDat),fs1);
                  CL(true,Stri(RechArt),fs1);
                  CL(False,Stri(Erweiterbar),fs1);
                end;

          FaktuVz.NextInt(nr,sn,found);
        end;
      fs1.free;
    end;
//Ende ExportFaktur

    procedure ExportStruktur(var fs1: TFilestream);
    var fn: string;
        StruktuSatz:StrukturType;
        sn: integer;
        st: astring;
        found: boolean;
    begin
      fn:=NormDirVz+OutputFolder+'STRUKTUR.CSV';
      try
        fs1:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs1:=nil;
      end;
      if fs1=nil then Exit;
      //Kopf der Datei
      CL(true,'Nummer  ',fs1);
      CL(true,'Stufe   ',fs1);
      CL(true,'Kennung ',fs1);
      CL(true,'Kuerzel ',fs1);
      CL(true,'KontoInland    ',fs1);
      CL(true,'KontoEgAusland ',fs1);
      CL(true,'KontoSoAusland ',fs1);
      CL(true,'AutoAuswert    ',fs1);
      CL(true,'IP1 ',fs1);
      CL(true,'IP2 ',fs1);
      CL(true,'IP3 ',fs1);
      CL(true,'IP4 ',fs1);
      CL(true,'IP5 ',fs1);
      CL(False,'Punkt   ',fs1);


      StrukturVz.FirstStr(st,sn,found);
      while found do
        begin
          LoadStruktur(sn,StruktuSatz);
          With StruktuSatz do
            if Nummer > 0
              then
                begin
                  CL(true,Stri(Nummer),fs1);
                  CL(true,Stri(Stufe),fs1);
                  CL(true,DecodeStruktur(Kennung, True),fs1);
                  CL(true,Kuerzel,fs1);
                  CL(true,Stri(KontoInland),fs1);
                  CL(true,Stri(KontoEgAusland),fs1);
                  CL(true,Stri(KontoSoAusland),fs1);
                  CL(true,Stri(AutoAuswert),fs1);
                  CL(true,Stri(IP[1]),fs1);
                  CL(true,Stri(IP[2]),fs1);
                  CL(true,Stri(IP[3]),fs1);
                  CL(true,Stri(IP[4]),fs1);
                  CL(true,Stri(IP[5]),fs1);
                  CL(False,Stri(Punkt),fs1);
                end;

          StrukturVz.NextStr(st,sn,found);
        end;
      fs1.free;
    end;
//Ende ExportStruktur

    procedure ExportErgebnis(var fs1: TFilestream);
    var fn: string;
        ErgSatz:ErgebnisType;
        nr: integer;
        st: astring;
        mNuller : TStringlist;
    I: Integer;
    begin
      fn:=NormDirVz+OutputFolder+'ERGEBNIS.CSV';
      try
        fs1:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs1:=nil;
      end;
      if fs1=nil then Exit;
      //Kopf der Datei
      CL(true,'Nummer         ',fs1);
      CL(true,'Kuerzel        ',fs1);
      CL(true,'TextDE         ',fs1);
      CL(true,'Alternativen1   ',fs1);
      CL(true,'Alternativen2   ',fs1);
      CL(true,'Alternativen3   ',fs1);
      CL(true,'Alternativen4   ',fs1);
      CL(true,'Alternativen5   ',fs1);
      CL(true,'Alternativen6   ',fs1);
      CL(true,'Alternativen7   ',fs1);
      CL(true,'Alternativen8   ',fs1);
      CL(true,'Alternativen9   ',fs1);
      CL(False,'Alternativen10   ',fs1);

     mNuller := TStringlist.Create;
     try
       for nr:=1 to fFilesize(fErgebnis)-1
       do begin
          fSeek(fErgebnis,nr);
          fRead(fErgebnis,ErgSatz);;
          With ErgSatz do
            if Nummer > 0
            then begin
              CL(true,Stri(Nummer),fs1);
              CL(true,Kuerzel,fs1);
              GetStr(st,TextDE,sizeOf(TextDE));
              CL(true,st,fs1);
              GetStr(st,Alternativen[1],sizeOf(Alternativen[1]));
              CL(true,St,fs1);
              GetStr(st,Alternativen[2],sizeOf(Alternativen[2]));
              CL(true,St,fs1);
              GetStr(st,Alternativen[3],sizeOf(Alternativen[3]));
              CL(true,St,fs1);
              GetStr(st,Alternativen[4],sizeOf(Alternativen[4]));
              CL(true,St,fs1);
              GetStr(st,Alternativen[5],sizeOf(Alternativen[5]));
              CL(true,St,fs1);
              GetStr(st,Alternativen[6],sizeOf(Alternativen[6]));
              CL(true,St,fs1);
              GetStr(st,Alternativen[7],sizeOf(Alternativen[7]));
              CL(true,St,fs1);
              GetStr(st,Alternativen[8],sizeOf(Alternativen[8]));
              CL(true,St,fs1);
              GetStr(st,Alternativen[9],sizeOf(Alternativen[9]));
              CL(true,St,fs1);
              GetStr(st,Alternativen[10],sizeOf(Alternativen[10]));
              CL(False,St,fs1);
            end
            else
              mNuller.Add(IntToStr(nr));
        end;//for
        fs1.free;

//        for I := 0 to mNuller.Count-1
//        do DeleteDatenSatz(fErgebnis,StrToInt(mNuller[i]));
     finally
       mNuller.Free;
     end;
    end;
//Ende ExportErgebnis

//XF 11.06.2015 Beginn
    procedure ExportErgebnis_2015(var fs1: TFilestream);
    var fn: string;
        ErgSatz:ErgebnisType;
        nr, i: integer;
        st: astring;
		    Stl: TStringList;
		//
    begin
      fn:=NormDirVz+OutputFolder+'ERGEBNIS_2015.CSV';
      try
        fs1:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs1:=nil;
      end;
      if fs1=nil then Exit;
      //Kopf der Datei
      CL(true,'Nummer         ',fs1);
      CL(true,'Kuerzel        ',fs1);
      CL(true,'TextDE         ',fs1);
      CL(true,'Alternativen1  ',fs1);
      CL(true,'Alternativen2  ',fs1);
      CL(true,'Alternativen3  ',fs1);
      CL(true,'Alternativen4  ',fs1);
      CL(true,'Alternativen5  ',fs1);
      CL(true,'Alternativen6  ',fs1);
      CL(true,'Alternativen7  ',fs1);
      CL(true,'Alternativen8  ',fs1);
      CL(true,'Alternativen9  ',fs1);
      CL(true,'Alternativen10 ',fs1);
      CL(true,'Legende_DE     ',fs1);
      CL(true,'Gruen_DE       ',fs1);
      CL(true,'Gelb_DE        ',fs1);
      CL(true,'Rot_DE         ',fs1);
      CL(true,'Legende_EN     ',fs1);
      CL(true,'Gruen_EN       ',fs1);
      CL(true,'Gelb_EN        ',fs1);
      CL(False,'Rot_EN         ',fs1);

     for nr:=1 to fFilesize(fErgebnis)-1 do
        begin
          fSeek(fErgebnis,nr);
          fRead(fErgebnis,ErgSatz);;
          With ErgSatz do
            if Nummer > 0
              then
                begin
                  CL(true,Stri(Nummer),fs1);
                  CL(true,Kuerzel,fs1);
                  //
                  //GetStr(st,TextDE,sizeOf(TextDE));
                  GetStrCRLFTAB(st,TextDE,sizeOf(TextDE));
                  CL(true,st,fs1);
                  //
                  for i:=1 to 10 do
                  begin
                    GetStr(st,Alternativen[i],sizeOf(Alternativen[i]));
                    CL(true,St,fs1);
                  end;
                  //
                  Stl:=TStringlist.Create;
                  GetStlFromBuffer(TextDE,Sizeof(TextDE),Stl);
                  while Stl.Count<8 do Stl.Add('');
                  st := StripCRLFTAB(Stl[0]);
                  for i:=1 to 7 do
                  begin
                    CL(true,st, fs1);
                    st := StripCRLFTAB(Stl[i]);
                  end;
                  CL(False,st,fs1);
                  Stl.Free;
                end;
        end;
      fs1.free;
    end;
//Ende ExportErgebnis
//XF 11.06.2015 Ende

    procedure ExportErgebnisText(var fs1: TFilestream);
    var fn: string;
        ErgSatz:ErgTextType;
        Sn: integer;
        st: astring;
    begin
      fn:=NormDirVz+OutputFolder+'ERGEBNIS_TEXT.CSV';
      try
        fs1:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs1:=nil;
      end;
      if fs1=nil then Exit;
      //Kopf der Datei
      CL(true,'Nummer         ',fs1);
      CL(true,'Kuerzel        ',fs1);
      CL(true,'Kennzeichen1   ',fs1);
      CL(False,'TextBlock      ',fs1);

      for sn:=1 to fFilesize(fErgebnistext)-1 do
        begin
          LoadErgText(sn,ErgSatz);
          With ErgSatz do
            if Nummer > 0
              then
                begin
                  CL(true,Stri(Nummer),fs1);
                  CL(true,Kuerzel,fs1);
                  GetStr(st, Kennzeichen, SizeOf(Kennzeichen));
                  CL(true,St,fs1);
                  GetStr(st,TextBlock,SizeOf(TextBlock));
                  CL(False,st,fs1);
                end;
        end;
      fs1.free;
    end;
//Ende ExportErgebnisText

    procedure ExportErgebnisText_2015(var fs1: TFilestream);
    var fn: string;
        ErgSatz:ErgTextType;
        Sn, i: integer;
        st: astring;
        Stl : TStringlist;
        l1 : integer;
    begin
      fn:=NormDirVz+OutputFolder+'ERGEBNIS_TEXT_2015.CSV';
      try
        fs1:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs1:=nil;
      end;
      if fs1=nil then Exit;
      //Kopf der Datei
      CL(true,'Nummer         ',fs1);
      CL(true,'Kuerzel        ',fs1);
      CL(true,'Kennzeichen1   ',fs1);
      CL(true,'TextBlockEN    ',fs1);
  	  CL(False,'TextBlockDE    ',fs1);

      Stl:=TStringlist.Create;

      for sn:=1 to fFilesize(fErgebnistext)-1 do
        begin
          LoadErgText(sn,ErgSatz);
          With ErgSatz do
            if Nummer > 0
              then
                begin
                  CL(true,Stri(Nummer),fs1);
                  CL(true,Kuerzel,fs1);
                  GetStr(st, Kennzeichen, SizeOf(Kennzeichen));
                  CL(true,St,fs1);

                  // English here
                  Stl.Clear;
                  st := '';
                  GetStlFromBuffer(Textblock,Sizeof(Textblock),Stl);
                  while (Stl.Count>0) and (Length(Stl[0])>0) do Stl.Delete(0);
                  if (Stl.Count>0) and (Length(Stl[0])=0) then Stl.Delete(0);
                  if stl.Count > 0
                    then for l1 := 0 to stl.Count-1 do st:=st+stl[l1];
                  CL(true,st,fs1);

                  //German here
                  Stl.Clear;
                  st := '';
                  GetStlFromBuffer(Textblock,Sizeof(Textblock),Stl);
                  i:=0;
                  while (i<Stl.Count) and (Length(Stl[i])>0) do
                  begin
                    st:=st+stl[i];
                    i:=i+1;
                  end;
                  CL(False,st,fs1);
                end;
        end;
      fs1.free;
    end;
//Ende ExportErgebnisText_2015

    procedure ExportPakete(var fs1, fs2: TFilestream);
    var fn: string;
        PaketSatz:PaketType;
        Sn, nr: integer;
        st: astring;
        found: boolean;
       I: Integer;
    begin
      fn:=NormDirVz+OutputFolder+'PAKET.CSV';
      try
        fs1:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs1:=nil;
      end;
      if fs1=nil then Exit;
      //Kopf der Datei
      CL(true,'Nummer',fs1);
      CL(true,'Kuerzel',fs1);
      CL(true,'Aenderungsdat',fs1);
      CL(true,'LangtextD',fs1);
      CL(true,'LangtextE',fs1);
      CL(true,'VkPreis1',fs1);
      CL(true,'VkPreis2',fs1);
      CL(true,'VkPreis3',fs1);
      CL(true,'VkPreis4',fs1);
      CL(true,'VkPreis5',fs1);
      CL(true,'VkPreis6',fs1);
      CL(true,'VkPreis7',fs1);
      CL(true,'VkPreis8',fs1);
      CL(true,'VkPreis9',fs1);
      CL(true,'VkPreis10',fs1);
      CL(true,'Kostenstelle1',fs1);
      CL(true,'Anteil1'      ,fs1);
      CL(true,'Kostenstelle2',fs1);
      CL(true,'Anteil2'      ,fs1);
      CL(true,'Kostenstelle3',fs1);
      CL(true,'Anteil3'      ,fs1);
      CL(true,'Kostenstelle4',fs1);
      CL(true,'Anteil4'      ,fs1);
      CL(true,'Kostenstelle5',fs1);
      CL(true,'Anteil5'      ,fs1);
      CL(true,'BiodataKoSt',fs1);
      CL(true,'BiodataKonto1',fs1);
      CL(true,'BiodataKonto2',fs1);
      CL(true,'BiodataKonto3',fs1);
      CL(true,'MaxRabatt',fs1);

      // MS 08.10.2020
      for i := 1 to cMaxPaketKunden do
        CL(true,'NurKunde' + IntToStr(i),fs1);

      CL(False,'Aktiv',fs1);

      fn:=NormDirVz+OutputFolder+'PAKET_ANALYSE.CSV';
      try
        fs2:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs2:=nil;
      end;
      if fs2=nil then Exit;
      CL(true,'Paket-Nr',fs2);
      CL(true,'Index',fs2);
      CL(true,'Analysecode1',fs2);
      CL(true,'Analysecode2',fs2);
      CL(true,'Analysecode3',fs2);
      CL(true,'Analysecode4',fs2);
      CL(true,'Analysecode5',fs2);
      CL(true,'Analysecode6',fs2);
      CL(true,'Analysecode7',fs2);
      CL(true,'Analysecode8',fs2);
      CL(true,'Analysecode9',fs2);
      CL(False,'Analysecode10',fs2);

      PaketVz.FirstInt(nr,sn,found);
      while found do
        begin
          LoadPaket(sn,PaketSatz);
          With PaketSatz do
            if Nummer > 0
              then
                begin
                  CL(true,Stri(Nummer),fs1);
                  CL(true,Kuerzel,fs1);
                  CL(true,DateTimeToStr(Aenderungsdat),fs1);
                  GetStr(st, LangtextD, SizeOf(LangtextD));
                  CL(true,st,fs1);
                  GetStr(st, LangtextE, SizeOf(LangtextE));
                  CL(true,st,fs1);
                  for I := 1 to 10 do CL(true,Rdm(VkPreis[I]),fs1);
                  CL(true,Stri(Kostenstellen[1].Kostenstelle),fs1);
                  CL(true,Stri(Kostenstellen[1].Anteil),fs1);
                  CL(true,Stri(Kostenstellen[2].Kostenstelle),fs1);
                  CL(true,Stri(Kostenstellen[2].Anteil),fs1);
                  CL(true,Stri(Kostenstellen[3].Kostenstelle),fs1);
                  CL(true,Stri(Kostenstellen[3].Anteil),fs1);
                  CL(true,Stri(Kostenstellen[4].Kostenstelle),fs1);
                  CL(true,Stri(Kostenstellen[4].Anteil),fs1);
                  CL(true,Stri(Kostenstellen[5].Kostenstelle),fs1);
                  CL(true,Stri(Kostenstellen[5].Anteil),fs1);
                  CL(true,stri(BiodataKoSt),fs1);
                  CL(true,stri(BiodataKonto[1]),fs1);
                  CL(true,stri(BiodataKonto[2]),fs1);
                  CL(true,stri(BiodataKonto[3]),fs1);
                  CL(true,Stri(MaxRabatt),fs1);
                  // MS 08.10.2020
                  for i := 1 to cMaxPaketKunden do
                    CL(true,Stri(NurKunde[i]),fs1);

//                  CL(true,Stri(NurKunde[1]),fs1);
//                  CL(true,Stri(NurKunde[2]),fs1);
//                  CL(true,Stri(NurKunde[3]),fs1);
//                  CL(true,Stri(NurKunde[4]),fs1);
//                  CL(true,Stri(NurKunde[5]),fs1);
//                  CL(true,Stri(NurKunde[6]),fs1);
//                  CL(true,Stri(NurKunde[7]),fs1);
//                  CL(true,Stri(NurKunde[8]),fs1);
//                  CL(true,Stri(NurKunde[9]),fs1);
//                  CL(true,Stri(NurKunde[10]),fs1);

                  CL(False,Stri(Integer(Aktiv)),fs1);

                  for I := 1 to 15 do
                    begin
                      CL(true,Stri(Nummer),fs2);
                      CL(true,Stri(I),fs2);
                      CL(true,Stri(AnalyseArr15[I].E[1]),fs2);
                      CL(true,Stri(AnalyseArr15[I].E[2]),fs2);
                      CL(true,Stri(AnalyseArr15[I].E[3]),fs2);
                      CL(true,Stri(AnalyseArr15[I].E[4]),fs2);
                      CL(true,Stri(AnalyseArr15[I].E[5]),fs2);
                      CL(true,Stri(AnalyseArr15[I].E[6]),fs2);
                      CL(true,Stri(AnalyseArr15[I].E[7]),fs2);
                      CL(true,Stri(AnalyseArr15[I].E[8]),fs2);
                      CL(true,Stri(AnalyseArr15[I].E[9]),fs2);
                      CL(False,Stri(AnalyseArr15[I].E[10]),fs2);
                    end;
               end;
          PaketVz.NextInt(nr,sn,found);
        end;
      fs1.free;
      fs2.free;
    end;
//Ende ExportPakete

    procedure ExportMethoden(var fs1: TFilestream);
    var fn: string;
        MethodeSatz:MethodeType;
        Sn, nr: integer;
        found: boolean;
    begin
      fn:=NormDirVz+OutputFolder+'METHODE.CSV';
      try
        fs1:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs1:=nil;
      end;
      if fs1=nil then Exit;
      //Kopf der Datei
      CL(true,'Nummer',fs1);
      CL(true,'Bezeichnung',fs1);
      CL(true,'Methode',fs1);
      CL(true,'VerfahrenD',fs1);
      CL(true,'VerfahrenE',fs1);
      CL(true,'Aenderungsdat',fs1);
      CL(true,'AccNac',fs1);
      CL(true,'fixiert',fs1);
      CL(False,'Selektion',fs1);



      MethodeNrVz.FirstInt(nr,sn,found);
      while found do
        begin
          LoadMethode(sn,MethodeSatz);
          With MethodeSatz do
            if Nummer > 0
              then
                begin
                  CL(true,Stri(Nummer),fs1);
                  CL(true,Bezeichnung,fs1);
                  CL(true,Methode,fs1);
                  CL(true,VerfahrenD,fs1);
                  CL(true,VerfahrenE,fs1);
                  CL(true,DateTimeToStr(Aenderungsdat),fs1);
                  CL(true,Stri(AccNac),fs1);
                  CL(true,Stri(fixiert),fs1);
                  CL(False,Selektion,fs1);
               end;
          MethodeNrVz.NextInt(nr,sn,found);
        end;
      fs1.free;
    end;
//Ende ExportMethoden

    procedure ExportFixPara(var fs1: TFilestream);
    var fn: string;
        ParaFixSatz:ParaFixType;
        I, J: integer;
        fh: TFilestream;
        ListName: astring;
    begin
      fn:=NormDirVz+OutputFolder+'FIXPARA.CSV';
      try
        fs1:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs1:=nil;
      end;
      if fs1=nil then Exit;
      //Kopf der Datei
      CL(true,'Liste      ',fs1);
      CL(true,'Nummer     ',fs1);
      CL(true,'Paranummer ',fs1);
      CL(true,'TextD      ',fs1);
      CL(true,'TextE      ',fs1);
      CL(true,'Preis      ',fs1);
      CL(true,'Methode    ',fs1);
      CL(true,'deaktiviert',fs1);
      CL(true,'rwFlag     ',fs1);
      CL(true,'Vorgaben_MinWertGruen ',fs1);
      CL(true,'Vorgaben_MaxWertGruen ',fs1);
      CL(true,'Vorgaben_MinWertGelb  ',fs1);
      CL(true,'Vorgaben_MaxWertGelb  ',fs1);
      CL(true,'Vorgaben_MaxWertNn    ',fs1);
      CL(true,'Vorgaben_MaxWertNb    ',fs1);
      CL(true,'Vorgaben_Einheit      ',fs1);
      CL(true,'Vorgaben_dp           ',fs1);
      CL(true,'PBFlag     ',fs1);
      CL(False,'Alt.Methode ',fs1);                                             //MD 06.11.2012


      for I  := 1 to 99 do
        begin
          OpenParaFix(I,fh);
          LoadParaFix(0,ParaFixSatz,fh);
          ListName:= Strip(ParaFixSatz.TextD);
          if length(Listname) > 0
            then
              begin
                For j:= 1 to 3000 do
                  begin
                    LoadParaFix(j,ParaFixSatz, fh);
                    With ParaFixSatz do
                      if (Nummer > 0)
                        then
                          begin
                            CL(true,Listname,fs1);
                            CL(true,Stri(I),fs1);
                            CL(true,Stri(Nummer),fs1);
                            CL(true,TextD,fs1);
                            CL(true,TextE,fs1);
                            CL(true,Rdm(Preis/100),fs1);
                            CL(true,Stri(Methode),fs1);
                            CL(true,Stri(deaktiviert),fs1);
                            CL(true,Stri(rwFlag),fs1);
                            CL(true,Strr(Vorgaben.MinWertGruen),fs1);
                            CL(true,Strr(Vorgaben.MaxWertGruen),fs1);
                            CL(true,Strr(Vorgaben.MinWertGelb),fs1);
                            CL(true,Strr(Vorgaben.MaxWertGelb),fs1);
                            CL(true,Strr(Vorgaben.MaxWertNn),fs1);
                            CL(true,Strr(Vorgaben.MaxWertNb),fs1);
                            CL(true,Vorgaben.Einheit,fs1);
                            CL(true,Stri(Vorgaben.dp),fs1);
                            CL(true,Stri(PBFlag),fs1);
                            CL(False,Stri(AltMethodeNr),fs1);                   //MD 06.11.2012
                          end;
                  end;
              end;
          fh.Free;
        end;
      fs1.free;
    end;
//Ende ExportParaFix

    procedure ExportVarPara(var fs1: TFilestream);
    var fn, sth: string;                                                        //MD 17.10.2012
        ParaVarSatz:ParaVarType;
        I, I1, J: integer;                                                      //MD 17.10.2012
        fh: TFilestream;
        ListName: astring;
        Stl: TStringList;                                                       //MD 17.10.2012
    begin
      fn:=NormDirVz+OutputFolder+'VARPARA.CSV';
      Stl:= TstringList.Create;                                                 //MD 17.10.2012
      try
        fs1:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs1:=nil;
      end;
      if fs1=nil then Exit;
      //Kopf der Datei
      CL(true,'Liste      ',fs1);
      CL(true,'Nummer     ',fs1);
      CL(true,'Paranummer ',fs1);
      CL(true,'TextD      ',fs1);
      CL(true,'TextE      ',fs1);
      CL(true,'deaktiviert',fs1);
      CL(False,'rwFlag     ',fs1);


      for I  := 1 to 99 do
        begin
          OpenParaVar(I,fh);
          LoadParaVar(0,ParaVarSatz,fh);
          ListName:= Strip(copy(ParaVarSatz.TextD,1,35));                       //MD 12.10.2012
          if length(Listname) > 0
            then
              begin
                For j:= 1 to 3000 do
                  begin
                    LoadParaVar(j,ParaVarSatz, fh);
                    With ParaVarSatz do
                      if (Nummer > 0)
                        then
                          begin
                            CL(true,Listname,fs1);
                            CL(True,Stri(I),fs1);
                            CL(true,Stri(Nummer),fs1);
//MD 12.10.2012 Beginn
                            GetStlfromBuffer(TextD,SizeOf(TextD),Stl);
                            sth:= '';
                            for I1 := 0 to Stl.Count -1 do Sth := Sth + Stl[I1] + ' ';
                            Stl.Clear;
                            CL(true,Sth,fs1);
                            GetStlfromBuffer(TextE,SizeOf(TextE),Stl);
                            sth:= '';
                            for I1 := 0 to Stl.Count -1 do Sth := Sth + Stl[I1] + ' ';
                            Stl.Clear;
                            CL(true,Sth,fs1);
//MD 12.10.2012 Ende
                            CL(true,Stri(deaktiviert),fs1);
                            CL(False,Stri(rwFlag),fs1);
                          end;
                  end;
              end;
          fh.Free;
        end;
      fs1.free;
    end;
//Ende ExportParaVar

    procedure ExportWerPara(var fs1: TFilestream);
    var fn, sth: string;                                                        //MD 12.10.2012
        ParaWerSatz:ParaWerType;
        I, I1, J: integer;                                                      //MD 12.10.2012
        fh: TFilestream;
        ListName: astring;
        Stl: TStringList;                                                       //MD 12.10.2012
    begin
      fn:=NormDirVz+OutputFolder+'WERPARA.CSV';
      Stl:= TstringList.Create;                                                 //MD 12.10.2012
      try
        fs1:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs1:=nil;
      end;
      if fs1=nil then Exit;
      //Kopf der Datei
      CL(true,'Liste      ',fs1);
      CL(true,'Nummer     ',fs1);
      CL(true,'Paranummer ',fs1);
      CL(true,'TextD      ',fs1);
      CL(true,'TextE      ',fs1);
      CL(true,'deaktiviert',fs1);
      CL(true,'rwFlag     ',fs1);
      CL(False,'ZusWert    ',fs1);


      for I  := 1 to 99 do
        begin
          OpenParaWer(I,fh);
          LoadParaWer(0,ParaWerSatz,fh);
          ListName:= Strip(copy(ParaWerSatz.TextD,1,35));                       //MD 12.10.2012
          if length(Listname) > 0
            then
              begin
                For j:= 1 to 3000 do
                  begin
                    LoadParaWer(j,ParaWerSatz, fh);
                    With ParaWerSatz do
                      if (Nummer > 0)
                        then
                          begin
                            CL(true,Listname,fs1);
                            CL(True,Stri(I),fs1);
                            CL(true,Stri(Nummer),fs1);
//MD 12.10.2012 Beginn
                            GetStlfromBuffer(TextD,SizeOf(TextD),Stl);
                            sth:= '';
                            for I1 := 0 to Stl.Count -1 do Sth := Sth + Stl[I1] + ' ';
                            Stl.Clear;
                            CL(true,Sth,fs1);
                            GetStlfromBuffer(TextE,SizeOf(TextE),Stl);
                            sth:= '';
                            for I1 := 0 to Stl.Count -1 do Sth := Sth + Stl[I1] + ' ';
                            Stl.Clear;
                            CL(true,Sth,fs1);
//MD 12.10.2012 Ende
                            CL(true,Stri(deaktiviert),fs1);
                            CL(true,Stri(rwFlag),fs1);
                            // MS 07.08.2020
                            // Wurde bisher nicht exportiert.
                            CL(False,Stri(ZusWert),fs1);
                          end;
                  end;
              end;
          fh.Free;
        end;
      fs1.free;
    end;
//Ende ExportWerPara

    procedure ExportZuText(var fs1: TFilestream);
    var fn: string;
        ZusatzTextSatz: ZusatzTextType;
        I, J: integer;
        fh: TFilestream;
        ListName: astring;
    begin
      fn:=NormDirVz+OutputFolder+'ZUTEXT.CSV';
      try
        fs1:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs1:=nil;
      end;
      if fs1=nil then Exit;
      //Kopf der Datei
      CL(true,'Liste      ',fs1);
      CL(true,'Nummer     ',fs1);
      CL(true,'TextD      ',fs1);
      CL(true,'TextE      ',fs1);
      CL(true,'deaktiviert',fs1);
      CL(False,'rwFlag     ',fs1);


      for I  := 1 to 99 do
        begin
          OpenZusatz(I,fh);
          LoadZusatz(0,ZusatzTextSatz,fh);
          ListName:= Strip(ZusatzTextSatz.TextD);
          if length(Listname) > 0
            then
              begin
                For j:= 1 to 3000 do
                  begin
                    LoadZusatz(j,ZusatzTextSatz, fh);
                    With ZusatzTextSatz do
                      if Nummer > 0
                        then
                          begin
                            CL(true,Listname,fs1);
                            CL(true,Stri(Nummer),fs1);
                            CL(true,TextD,fs1);
                            CL(true,TextE,fs1);
                            CL(true,Stri(deaktiviert),fs1);
                            CL(False,Stri(rwFlag),fs1);
                          end;
                  end;
              end;
          fh.Free;
        end;
      fs1.free;
    end;
//Ende ExportZuText

    procedure ExportZugriff(var fs1, fs2: TFilestream);
    var fn: string;
        ZugriffSatz:ZugriffType;
        Sn, nr: integer;
        found: boolean;
        st: astring;
    begin
      fn:=NormDirVz+OutputFolder+'ZUGRIFF.CSV';
      try
        fs1:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs1:=nil;
      end;
      if fs1=nil then Exit;
      //Kopf der Datei
      CL(true,'Nummer          ',fs1);
      CL(true,'AenderungsDat   ',fs1);
      CL(true,'Kuerzel         ',fs1);
      CL(true,'Kurzname        ',fs1);
      CL(true,'Vorname         ',fs1);
      CL(true,'Nachname        ',fs1);
      CL(true,'Strasse         ',fs1);
      CL(true,'Plz             ',fs1);
      CL(true,'Ort             ',fs1);
      CL(true,'Telefon         ',fs1);
      CL(true,'Telefax         ',fs1);
      CL(true,'Handy           ',fs1);
      CL(true,'Email           ',fs1);
      CL(true,'Eintritt        ',fs1);
      CL(true,'Austritt        ',fs1);
      CL(true,'Selektion       ',fs1);
      CL(true,'PersonalFoto    ',fs1);
      CL(true,'Kennwort        ',fs1);
      CL(true,'UnterschriftDatei',fs1);
      CL(true,'Laborleiter     ',fs1);
      CL(true,'TaetigkeitKz    ',fs1);
      CL(true,'PersonalNummer  ',fs1);
      CL(true,'Funktion        ',fs1);
      CL(true,'Bemerkung       ',fs1);
      CL(true,'FunktionE       ',fs1);
      CL(False,'Laborant        ',fs1);

      fn:=NormDirVz+OutputFolder+'ZUGRIFF_ERLAUBT.CSV';
      try
        fs2:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs2:=nil;
      end;
      if fs2=nil then Exit;
      //Kopf der Datei
      CL(true,'Usernummer',fs2);
      CL(true,'Userkürzel',fs2);
      CL(true,'1=Programm starten',fs2);
      CL(true,'2=Zugriffsteuerung anwählen',fs2);
      CL(true,'3=Mitarbeiterverwaltung aufrufen',fs2);
      CL(true,'4=einen Mitarbeitersatz öffnen',fs2);
      CL(true,'5=einen Mitarbeitersatz ändern',fs2);
      CL(true,'6=einen neuen Mitarbeitersatz anlegen',fs2);
      CL(true,'7=einen Mitarbeitersatz löschen',fs2);
      CL(true,'8=Mitarbeiter-Kennwort einrichten',fs2);
      CL(true,'9=Prüfleiter-Anwesenheit bearbeiten',fs2);
      CL(true,'10=Analysenverwaltung aufrufen',fs2);
      CL(true,'11=eine Analyse öffnen',fs2);
      CL(true,'12=eine Analyse ändern',fs2);
      CL(true,'13=eine neue Analyse anlegen',fs2);
      CL(true,'14=eine Analyse löschen',fs2);
      CL(true,'15=Analysenpreise sehen',fs2);
      CL(true,'16=Analysenpreise ändern',fs2);
      CL(true,'17=Strukturen ändern',fs2);
      CL(true,'18=eine Struktur anlegen oder löschen',fs2);
      CL(true,'20=Kundenverwaltung aufrufen',fs2);
      CL(true,'21=einen Kunden öffnen',fs2);
      CL(true,'22=einen Kunden ändern',fs2);
      CL(true,'23=einen neuen Kunden anlegen',fs2);
      CL(true,'24=einen Kunden löschen',fs2);
      CL(true,'25=Probeneingang-Notizen verändern',fs2);
      CL(true,'26=eine Kundenliste auf Papier abrufen',fs2);
      CL(true,'27=eine Kundenliste für Excel speichern',fs2);
      CL(true,'28=Faktudaten im Kundensatz sehen',fs2);
      CL(true,'29=Faktudaten im Kundensatz ändern',fs2);
      CL(true,'30=Lieferantenverwaltung aufrufen',fs2);
      CL(true,'31=einen Lieferanten öffnen',fs2);
      CL(true,'32=einen Lieferanten ändern',fs2);
      CL(true,'33=einen neuen Lieferanten anlegen',fs2);
      CL(true,'34=einen Lieferanten löschen',fs2);
      CL(true,'35=eine Lieferantenliste auf Papier drucken',fs2);
      CL(true,'36=Ergebnistext-Verwaltung aufrufen',fs2);
      CL(true,'37=einen Ergebnistext öffnen',fs2);
      CL(true,'38=einen Ergebnistext ändern',fs2);
      CL(true,'39=einen Ergebnistext anlegen oder löschen',fs2);
      CL(true,'40=Artikelverwaltung aufrufen',fs2);
      CL(true,'41=einen Artikel öffnen',fs2);
      CL(true,'42=einen Artikel ändern',fs2);
      CL(true,'43=einen neuen Artikel anlegen',fs2);
      CL(true,'44=einen Artikel löschen',fs2);
      CL(true,'45=besondere Bearbeitungsschritte',fs2);
      CL(true,'50=Methodenverwaltung aufrufen',fs2);
      CL(true,'51=eine Methode öffnen',fs2);
      CL(true,'52=eine Methode ändern',fs2);
      CL(true,'53=eine Methode anlegen oder löschen',fs2);
      CL(true,'54=eine feste Parameterliste anlegen',fs2);
      CL(true,'55=eine feste Parameterliste bearbeiten',fs2);
      CL(true,'56=einen festen Parameter anlegen/löschen',fs2);
      CL(true,'60=Probenverwaltung aufrufen',fs2);
      CL(true,'61=eine Probe aufrufen',fs2);
      CL(true,'62=eine Probe ändern',fs2);
      CL(true,'63=eine Probe abschließen',fs2);
      CL(true,'64=eine Probe erneut öffnen',fs2);
      CL(true,'65=eine Probe ergänzen',fs2);
      CL(true,'66=eine vorläufige Probe aufrufen',fs2);
      CL(true,'67=eine Probe löschen',fs2);
      CL(true,'68=eine vorläufige Probe anlegen/löschen',fs2);
      CL(true,'69=eine vorläufige Probe ändern',fs2);
      CL(true,'70=einen Prüfbericht aufrufen',fs2);
      CL(true,'71=einen Prüfbericht eingeben',fs2);
      CL(true,'72=einen Prüfbericht abschließen',fs2);
      CL(true,'73=einen Prüfbericht drucken',fs2);
      CL(true,'74=einen Prüfbericht als PDF drucken',fs2);
      CL(true,'75=einen Prüfbericht erneut öffnen',fs2);
      CL(true,'76=Bestimmungsgrenzen in Ergebnismaske editieren',fs2);
      CL(true,'77=Bestimmte Felder im Probeneingang editieren',fs2);
      CL(true,'80=Datenaustausch in der Filiale ausgeben',fs2);
      CL(true,'81=Datenaustausch in der Filiale einlesen',fs2);
      CL(true,'82=Datenaustausch in der Zentrale ausgeben',fs2);
      CL(true,'83=Datenaustausch in der Zentrale einlesen',fs2);
      CL(true,'84=Systemstammdaten bearbeiten',fs2);
      CL(true,'85=Datensicherung des LaDIS ausführen',fs2);
      CL(true,'86=Update aus dem Internet einspielen',fs2);
      CL(true,'87=Sprachendatei bearbeiten/übersetzen',fs2);
      CL(true,'90=eine variable Parameterliste anlegen',fs2);
      CL(true,'91=eine variable Parameterliste bearbeiten',fs2);
      CL(true,'92=einen variablen Parameter anlegen/löschen',fs2);
      CL(true,'93=eine Wert-in-Textform-Liste anlegen',fs2);
      CL(true,'94=eine Wert-in-Textform-Liste bearbeiten',fs2);
      CL(true,'95=einen Wert-in-Textform anlegen/löschen',fs2);
      CL(true,'96=eine Hilfsliste bearbeiten',fs2);
      CL(true,'97=einen Wert in einer Hilfsliste anlegen/löschen',fs2);
      CL(true,'98=einen Paketpreis ändern',fs2);
      CL(true,'99=einen Paketpreis anlegen/löschen',fs2);
      CL(true,'100=Auswertungen ansehen/abrufen/drucken',fs2);
      CL(true,'101=eine Auftragsbestätigung drucken',fs2);
      CL(true,'102=einen Wenn/Dann-Schritt auslösen',fs2);
      CL(true,'103=eine Wenn/Dann-Stufe zuordnen',fs2);
      CL(true,'104=eine Nachuntersuchung zuordnen',fs2);
      CL(true,'105=eine PA-Nummer zum Prüfbericht ändern',fs2);
      CL(true,'106=eine PA-Nummer ändern',fs2);
      CL(true,'107=eine Textliste ändern',fs2);
      CL(true,'108=einen festen Parameter bearbeiten',fs2);
      CL(true,'109=eine weitere Probe anlegen (Serie)',fs2);
      CL(true,'110=einen Prüfauftrag drucken',fs2);
      CL(true,'111=Einwaage-Text in einer Analysenart ändern',fs2);
      CL(true,'112=Unterauftragnehmer in Analysenart ändern',fs2);
      CL(true,'113=Notizen in Analysenart ändern',fs2);
      CL(true,'114=Liste xx abrufen',fs2);
      CL(true,'115=Liste xx abrufen',fs2);
      CL(true,'116=Liste xx abrufen',fs2);
      CL(true,'117=Excel-Ausgabe von Analysenwerten abrufen',fs2);
      CL(true,'118=Liste einer wählbaren Analyse abrufen',fs2);
      CL(true,'119=Alle Prüfberichte eines Kunden abrufen',fs2);
      CL(true,'120=Meldung an Veterinäramt abrufen',fs2);
      CL(true,'121=Excel-Ausgabe Liste der Schwermetalle',fs2);
      CL(true,'122=Analysenauswertung über mehrere Jahre abrufen',fs2);
      CL(true,'123=Welcher Kunde hat eine Analyse gehabt',fs2);
      CL(true,'124=Anzahl PIs und PBs ermitteln',fs2);
      CL(true,'125=Produktbewertung abrufen',fs2);
      CL(true,'126=Statistik der Proben abrufen',fs2);
      CL(true,'127=Liste der Proben einer Analyse mit rot/gelb/grün',fs2);
      CL(true,'128=Liste xx abrufen',fs2);
      CL(true,'129=Liste xx abrufen',fs2);
      CL(true,'130=Liste xx abrufen',fs2);
      CL(true,'199=Programmiererzugriff erlauben',fs2);
      CL(true,'200=allgemeine Infos bearbeiten',fs2);
      CL(true,'201=allgemeine Infos ändern',fs2);
      CL(true,'202=allgemeine Infos anlegen oder löschen',fs2);
      CL(true,'209=LaFaktu starten',fs2);
      CL(true,'210=einen Briefkopf bearbeiten',fs2);
      CL(true,'211=Fibu-Übergabe ausführen',fs2);
      CL(true,'212=Rechnungsausgangsliste abrufen',fs2);
      CL(true,'213=Prüfauftrag-Nummernliste abrufen',fs2);
      CL(true,'214=Kundenumsatzliste abrufen',fs2);
      CL(true,'220=Angebote aufrufen',fs2);
      CL(true,'221=ein neues Angebot erstellen',fs2);
      CL(true,'222=ein Angebot öffnen',fs2);
      CL(true,'223=ein Angebot ändern/löschen',fs2);
      CL(true,'230=Rechnungen aufrufen',fs2);
      CL(true,'231=eine neue allgemeine Rechnung erstellen',fs2);
      CL(true,'232=eine Rechnung öffnen',fs2);
      CL(true,'233=eine Rechnung ändern/löschen',fs2);
      CL(true,'234=eine neue Prüfauftrag-Rechnung anlegen',fs2);
      CL(true,'235=eine neue Gutschrift anlegen',fs2);
      CL(true,'240=LaBest starten',fs2);
      CL(true,'241=einen Briefkopf bearbeiten',fs2);
      CL(true,'242=Artikelverwaltung aufrufen',fs2);
      CL(true,'243=Artikel eingeben/korrigieren',fs2);
      CL(true,'244=Lieferanten aufrufen',fs2);
      CL(true,'250=eine Bestellung hinzufügen',fs2);
      CL(true,'251=eine Bestellliste abrufen',fs2);
      CL(true,'252=eine Bestellung korrigieren/löschen',fs2);
      CL(true,'253=eine Bestellung zusammenfassen',fs2);
      CL(true,'254=eine Bestellung drucken/absenden',fs2);
      CL(true,'260=Kundenadressdaten und Ansprechpartner editieren',fs2);
      CL(true,'261=Kundenstatus editieren',fs2);
      CL(true,'262=Kundensprache ändern',fs2);
      CL(true,'263=Berichtsanschrift editieren',fs2);
      CL(true,'78=Pruefberichte Autorisieren',fs2);
      CL(False,'79=PI inaus Labor setzen',fs2);

      ZugriffNrVz.FirstInt(nr,sn,found);
      while found do
        begin
          LoadZugriff(sn,ZugriffSatz);
          With ZugriffSatz do
            if Nummer > 0
              then
                begin
                  CL(true,Stri(Nummer),fs1);
                  CL(true,DateTimeToStr(AenderungsDat),fs1);
                  CL(true,Kuerzel,fs1);
                  CL(true,Kurzname,fs1);
                  CL(true,Vorname,fs1);
                  CL(true,Nachname,fs1);
                  CL(true,Strasse,fs1);
                  CL(true,Plz,fs1);
                  CL(true,Ort,fs1);
                  CL(true,Telefon,fs1);
                  CL(true,Telefax,fs1);
                  CL(true,Handy,fs1);
                  CL(true,Email,fs1);
                  CL(true,DatumStri(Eintritt),fs1);
                  CL(true,DatumStri(Austritt),fs1);
                  CL(true,Selektion,fs1);
                  CL(true,PersonalFoto,fs1);
                  CL(true,Kennwort,fs1);
                  CL(true,UnterschriftDatei,fs1);
                  CL(true,Stri(Laborleiter),fs1);
                  CL(true,Stri(TaetigkeitKz),fs1);
                  CL(true,Stri(PersonalNummer),fs1);
                  CL(true,Funktion,fs1);
                  GetStr(st,Bemerkung,SizeOf(Bemerkung));
                  CL(true,st,fs1);
                  CL(true,FunktionE,fs1);
                  CL(False,Stri(Laborant),fs1);

                  CL(true,Stri(Nummer),fs2);
                  CL(true,Kuerzel,fs2);
                  If IsSet(1,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(2,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(3,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(4,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(5,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(6,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(7,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(8,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(9,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(10,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(11,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(12,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(13,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(14,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(15,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(16,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(17,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(18,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(20,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(21,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(22,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(23,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(24,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(25,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(26,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(27,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(28,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(29,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(30,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(31,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(32,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(33,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(34,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(35,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(36,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(37,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(38,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(39,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(40,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(41,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(42,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(43,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(44,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(45,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(50,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(51,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(52,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(53,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(54,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(55,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(56,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(60,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(61,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(62,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(63,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(64,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(65,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(66,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(67,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(68,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(69,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(70,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(71,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(72,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(73,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(74,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(75,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(76,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(77,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(80,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(81,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(82,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(83,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(84,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(85,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(86,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(87,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(90,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(91,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(92,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(93,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(94,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(95,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(96,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(97,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(98,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(99,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(100,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(101,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(102,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(103,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(104,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(105,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(106,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(107,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(108,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(109,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(110,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(111,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(112,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(113,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(114,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(115,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(116,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(117,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(118,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(119,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(120,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(121,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(122,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(123,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(124,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(125,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(126,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(127,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(128,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(129,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(130,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(199,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(200,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(201,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(202,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(209,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(210,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(211,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(212,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(213,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(214,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(220,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(221,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(222,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(223,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(230,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(231,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(232,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(233,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(234,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(235,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(240,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(241,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(242,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(243,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(244,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(250,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(251,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(252,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(253,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(254,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(260,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(261,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(262,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(263,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(78,Erlaubt) then CL(true,'1', fs2) else CL(true,'0', fs2);
                  If IsSet(79,Erlaubt) then CL(False,'1', fs2) else CL(False,'0', fs2);

               end;
          ZugriffNrVz.NextInt(nr,sn,found);
        end;
      fs1.free;
      fs2.Free;
    end;
//Ende ExportZugriff

    procedure ExportAngebote(var fs1, fs2: TFilestream);
    var fn: string;
        fh, fh2: TFilestream;
        AngKopfSatz: AngebotType;
        AngPosSatz: AngebotPostenType;
        I, P, mx, mx1, snr, snr1, Artikel : integer;
        st: astring;
        procedure Angebotsposten_Verdichten(var fh1:TFilestream; var APSatz:AngebotPostenType; var Pos:integer; var snr:integer; var st:astring; var MerkArtNr: Integer; DataSets: Integer);
        var hAPSatz: AngebotPostenType;

        begin {Angebotsposten_Verdichten}
          st:= strip(APSatz.Bezeichnung);
          if APsatz.LaNummer <> 0 then
            begin
              MerkArtNr:= APSatz.LaNummer;
              snr:= snr + 1;
              fh1.Position:=SNr*Sizeof(hAPSatz);
              fh1.Read(hAPSatz,Sizeof(hAPSatz));
              while (hAPsatz.LaNummer = 0) and (hAPSatz.Einzelpreis = 0) and (DataSets > snr) do
                begin
                  st:= st + ' |'+ strip(hAPsatz.Bezeichnung);
                  snr:= snr + 1;
                  fh1.Position:=SNr*Sizeof(hAPSatz);
                  fh1.Read(hAPSatz,Sizeof(hAPSatz));
                End;
            end
          else
            Begin
              if APSatz.Einzelpreis <> 0 then
                begin
                  APSatz.LaNummer := MerkArtNr;
                end;
              snr:= snr + 1;
              fh1.Position:=SNr*Sizeof(hAPSatz);
              fh1.Read(hAPSatz,Sizeof(hAPSatz));
              while (hAPsatz.LaNummer = 0) and (hAPSatz.Einzelpreis = 0) and (DataSets > snr) do
                begin
                  st:= st + ' |'+ strip(hAPsatz.Bezeichnung);
                  snr:= snr + 1;
                  fh1.Position:=SNr*Sizeof(hAPSatz);
                  fh1.Read(hAPSatz,Sizeof(hAPSatz));
                end;
            End;
          Pos:= Pos + 1;
        end; {Angebotsposten_Verdichten}

    begin
      fn:=NormDirVz+OutputFolder+'ANGEBOT.CSV';
      try
        fs1:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs1:=nil;
      end;
      if fs1=nil then Exit;
      //Kopf der Datei
       CL(true,'Nummer         ',fs1);
       CL(true,'Kuerzel        ',fs1);
       CL(true,'Aenderungsdat  ',fs1);
       CL(true,'KuNummer       ',fs1);
       CL(true,'KuName1        ',fs1);
       CL(true,'KuName2        ',fs1);
       CL(true,'KuName3        ',fs1);
       CL(true,'KuStrasse      ',fs1);
       CL(true,'KuOrt          ',fs1);
       CL(true,'KuTelefon      ',fs1);
       CL(true,'KuLand         ',fs1);
       CL(true,'PreisTabelle   ',fs1);
       CL(true,'BestellDat     ',fs1);
       CL(true,'Kopftext       ',fs1);
       CL(true,'Fusstext       ',fs1);
       CL(true,'ErfasstVon     ',fs1);
       CL(true,'RechnungFlag   ',fs1);
       CL(true,'RechDat        ',fs1);
       CL(true,'RechnungNummer ',fs1);
       CL(true,'Sprache        ',fs1);
       CL(true,'MwstKz         ',fs1);
       CL(true,'AltRgKopf      ',fs1);
       CL(true,'ErfassKuerzel  ',fs1);
       CL(false,'ErfassNr       ',fs1);

      fn:=NormDirVz+OutputFolder+'ANGEBOTPOS.CSV';
      try
        fs2:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs2:=nil;
      end;
      if fs2=nil then Exit;
      // Kopf der Datei
      CL(true,'AngNr          ',fs2);
      CL(true,'Pos            ',fs2);
      CL(true,'LaNummer       ',fs2);
      CL(true,'Bezeichnung    ',fs2);
      CL(true,'Bestimmgrenze  ',fs2);
      CL(true,'Menge          ',fs2);
      CL(true,'Einzelpreis    ',fs2);
      CL(true,'Endpreis       ',fs2);
      CL(true,'RabattProzent  ',fs2);
      CL(true,'MwstKz         ',fs2);
      CL(true,'KennzFett      ',fs2);
      CL(true,'KennzNeu       ',fs2);
      CL(true,'Listenpreis    ',fs2);
      CL(false,'Anzahl         ',fs2);

      for I  := 2005 to YearOf(Now()) do
        begin
          fh:=nil;
          fn:=NormDirVz+'LAFAKTU\R'+ Noblank(Stri(I))+ '\ANGEBOT'+'.DES'; //##
          if FileExists(fn)=true then fh:=TFileStream.Create(fn,fmOpenReadWrite or fmShareDenyNone);

          if fh <> nil
            then
              begin
                mx:=fh.Size div Sizeof(AngKopfSatz);
                snr:= 0;
                while (mx > 0) and (SNr < MX)  do
                  begin
                    Clear(AngKopfSatz,Sizeof(AngKopfSatz));
                    fh.Position:=SNr*Sizeof(AngKopfSatz);
                    fh.Read(AngKopfSatz,Sizeof(AngKopfSatz));
                    EntschluesselnBuf(AngKopfSatz,sizeOf(AngKopfSatz));
                    With AngKopfSatz do
                      if (Nummer > 0) and (Nummer <= 100000)
                        then
                          begin
//                           Trace('Angebot Kopf Nr. '+Stri(Nummer));
                             CL(true,Stri(Nummer),fs1);
                             CL(true,Kuerzel,fs1);
                             CL(true,DateTimeToStr(Aenderungsdat),fs1);
                             CL(true,Stri(KuNummer),fs1);
                             CL(true,KuName1,fs1);
                             CL(true,KuName2,fs1);
                             CL(true,KuName3,fs1);
                             CL(true,KuStrasse,fs1);
                             CL(true,KuOrt,fs1);
                             CL(true,KuTelefon,fs1);
                             CL(true,KuLand,fs1);
                             CL(true,Stri(PreisTabelle),fs1);
                             CL(true,DatumStri(BestellDat),fs1);
                             GetStr(st, Kopftext, SizeOf(Kopftext));
                             CL(true,st,fs1);
                             GetStr(st, Fusstext, SizeOf(Fusstext));
                             CL(true,st,fs1);
                             GetStr(st, ErfasstVon, SizeOf(ErfasstVon));
                             CL(true,st,fs1);
                             CL(true,Stri(RechnungFlag),fs1);
                             CL(true,DatumStri(RechDat),fs1);
                             CL(true,RechnungNummer,fs1);
                             CL(true,Stri(Sprache),fs1);
                             CL(true,Stri(MwstKz),fs1);
                             CL(true,Stri(AltRgKopf),fs1);
                             GetStr(st, ErfassKuerzel, SizeOf(ErfassKuerzel));
                             CL(true,st,fs1);
                             CL(false,Stri(ErfassNr),fs1);

//Nun die zugehörigen AngPos laden
                            fh2:=nil;
                            fn:=NormDirVz+'LAFAKTU\R'+ Noblank(Stri(I))+ '\N' + Noblank(Stri(Nummer))+'.DES'; //##
                            if FileExists(fn)=true then fh2:=TFileStream.Create(fn,fmOpenReadWrite or fmShareDenyNone)
                                                   else
                                                     begin
                                                       fn:=NormDirVz+'LAFAKTU\R'+ Noblank(Stri(I))+ '\A' + Noblank(Stri(Nummer))+'.DES'; //##
                                                       if FileExists(fn)=true then fh2:=TFileStream.Create(fn,fmOpenReadWrite or fmShareDenyNone);
                                                     end;
                            if fh2 <> nil
                              then
                                begin
//                                  Trace('Angebot Pos Nr. ' + Stri(Nummer));
                                  mx1:=fh2.Size div Sizeof(AngPosSatz);
                                  snr1:= 0;
                                  P:=0;
                                  Artikel:= 0;
                                  while (mx1 > 0) and (SNr1 < MX1)  do
                                    begin
                                      Clear(AngPosSatz,Sizeof(AngPosSatz));
                                      fh2.Position:=SNr1*Sizeof(AngPosSatz);
                                      fh2.Read(AngPosSatz,Sizeof(AngPosSatz));
//                                      EntschluesselnBuf(AngPosSatz,sizeOf(AngPosSatz));
                                      Angebotsposten_Verdichten(fh2,AngPosSatz,P,snr1,st,Artikel,mx1);
                                      With AngPosSatz do
                                        begin
                                          if LaNummer > 0 then
                                            Begin
                                              CL(true,Stri(Nummer),fs2);
                                              CL(true,Stri(P),fs2);
                                              CL(true,Stri(LaNummer),fs2);
                                              //GetStr(st, Bezeichnung, SizeOf(Bezeichnung));
                                              st := StringReplace(st,#$A,'',[rfReplaceAll]);
                                              st := StringReplace(st,#$D,'',[rfReplaceAll]);
                                              CL(true,st,fs2);
                                              CL(true,Bestimmgrenze,fs2);
                                              CL(true,Rdm(Menge),fs2);
                                              CL(true,Rdm(Einzelpreis/100),fs2);
                                              CL(true,Rdm(Endpreis/100),fs2);
                                              CL(true,Stri(RabattProzent),fs2);
                                              CL(true,Stri(MwstKz),fs2);
                                              CL(true,Stri(KennzFett),fs2);
                                              CL(true,Stri(KennzNeu),fs2);
                                              CL(true,Rdm(Listenpreis/100),fs2);
                                              CL(false,Stri(Anzahl),fs2);
                                            end;
                                        end;
//                                      snr1:=snr1 + 1;
                                    end;
                                end;
                            fh2.Free;
                          end;
                     snr:=snr + 1;
                  end;
              end;
          fh.Free;
        end;

//Aktuelle Angebote
        fh:=nil;
        fn:=NormDirVz+'LAFAKTU\R0\ANGEBOT'+'.DES'; //##
        if FileExists(fn)=true then fh:=TFileStream.Create(fn,fmOpenReadWrite or fmShareDenyNone);

        if fh <> nil
          then
            begin
              mx:=fh.Size div Sizeof(AngKopfSatz);
              snr:= 0;
              while (mx > 0) and (SNr < MX)  do
                begin
                  Clear(AngKopfSatz,Sizeof(AngKopfSatz));
                  fh.Position:=SNr*Sizeof(AngKopfSatz);
                  fh.Read(AngKopfSatz,Sizeof(AngKopfSatz));
                  EntschluesselnBuf(AngKopfSatz,sizeOf(AngKopfSatz));
                  With AngKopfSatz do
                    if (Nummer > 0) and (Nummer <= 100000)
                      then
                        begin
                           CL(true,Stri(Nummer),fs1);
                           CL(true,Kuerzel,fs1);
                           CL(true,DateTimeToStr(Aenderungsdat),fs1);
                           CL(true,Stri(KuNummer),fs1);
                           CL(true,KuName1,fs1);
                           CL(true,KuName2,fs1);
                           CL(true,KuName3,fs1);
                           CL(true,KuStrasse,fs1);
                           CL(true,KuOrt,fs1);
                           CL(true,KuTelefon,fs1);
                           CL(true,KuLand,fs1);
                           CL(true,Stri(PreisTabelle),fs1);
                           CL(true,DatumStri(BestellDat),fs1);
                           GetStr(st, Kopftext, SizeOf(Kopftext));
                           CL(true,st,fs1);
                           GetStr(st, Fusstext, SizeOf(Fusstext));
                           CL(true,st,fs1);
                           GetStr(st, ErfasstVon, SizeOf(ErfasstVon));
                           CL(true,st,fs1);
                           CL(true,Stri(RechnungFlag),fs1);
                           CL(true,DatumStri(RechDat),fs1);
                           CL(true,RechnungNummer,fs1);
                           CL(true,Stri(Sprache),fs1);
                           CL(true,Stri(MwstKz),fs1);
                           CL(true,Stri(AltRgKopf),fs1);
                           GetStr(st, ErfassKuerzel, SizeOf(ErfassKuerzel));
                           CL(true,st,fs1);
                           CL(false,Stri(ErfassNr),fs1);

//Nun die zugehörigen AngPos laden
                          fh2:=nil;
                          fn:=NormDirVz+'LAFAKTU\R0\N' + Noblank(Stri(Nummer))+'.DES'; //##
                          if FileExists(fn)=true then fh2:=TFileStream.Create(fn,fmOpenReadWrite or fmShareDenyNone)
                                                 else
                                                   begin
                                                     fn:=NormDirVz+'LAFAKTU\R0\A' + Noblank(Stri(Nummer))+'.DES'; //##
                                                     if FileExists(fn)=true then fh2:=TFileStream.Create(fn,fmOpenReadWrite or fmShareDenyNone);
                                                   end;
                          if fh2 <> nil
                            then
                              begin
                                mx1:=fh2.Size div Sizeof(AngPosSatz);
                                snr1:= 0;
                                P:=0;
                                Artikel:= 0;
                                while (mx1 > 0) and (SNr1 < MX1)  do
                                  begin
                                    Clear(AngPosSatz,Sizeof(AngPosSatz));
                                    fh2.Position:=SNr1*Sizeof(AngPosSatz);
                                    fh2.Read(AngPosSatz,Sizeof(AngPosSatz));
                                    Angebotsposten_Verdichten(fh2,AngPosSatz,P,snr1,st,Artikel,mx1);
//                                      EntschluesselnBuf(AngPosSatz,sizeOf(AngPosSatz));
                                    With AngPosSatz do
                                      begin
                                        if LaNummer > 0 then
                                          Begin
                                            CL(true,Stri(Nummer),fs2);
                                            CL(true,Stri(P{SNr1+1}),fs2);
                                            CL(true,Stri(LaNummer),fs2);
    //                                        GetStr(st, Bezeichnung, SizeOf(Bezeichnung));
                                            st := StringReplace(st,#$A,'',[rfReplaceAll]);
                                            st := StringReplace(st,#$D,'',[rfReplaceAll]);
                                            CL(true,st,fs2);
                                            CL(true,Bestimmgrenze,fs2);
                                            CL(true,Rdm(Menge),fs2);
                                            CL(true,Rdm(Einzelpreis/100),fs2);
                                            CL(true,Rdm(Endpreis/100),fs2);
                                            CL(true,Stri(RabattProzent),fs2);
                                            CL(true,Stri(MwstKz),fs2);
                                            CL(true,Stri(KennzFett),fs2);
                                            CL(true,Stri(KennzNeu),fs2);
                                            CL(true,Rdm(Listenpreis/100),fs2);
                                            CL(false,Stri(Anzahl),fs2);
                                        End;
                                      end;
//                                    snr1:=snr1 + 1;
                                  end;
                              end;
                          fh2.Free;
                        end;
                   snr:=snr + 1;
                end;
            end;
        fh.Free;
      fs1.free;
      fs2.free;
    end;
//Ende ExportAngebote

    procedure ExportAuftragsdatei(var fs1, fs2: TFilestream);
    var fn: string;
        fh, fh2: TFilestream;
        AufKopfSatz: AuftragType;
        AufPosSatz: AuftragPostenType;
        I, P, mx, mx1, snr, snr1, ArtNr, mJahr : integer;
        st: astring;
        G189 : Boolean;

        procedure Auftragsposten_Verdichten(var fh1:TFilestream; var APSatz:AuftragPostenType; var Pos:integer; var snr:integer; var st:astring; var MerkArtNr:integer; DataSets: Integer);
        var hAPSatz: AuftragPostenType;

        begin {Auftragsposten_Verdichten}
          st:= strip(APSatz.Bezeichnung);
          try
            if APsatz.LaNummer <> 0 then
              begin
                MerkArtNr:= APSatz.LaNummer;
                snr:= snr + 1;
                fh1.Position:=SNr*Sizeof(hAPSatz);
                fh1.Read(hAPSatz,Sizeof(hAPSatz));
                while (hAPsatz.LaNummer = 0) and (hAPSatz.Einzelpreis = 0) and (DataSets > snr) do
                  begin
                    st:= st + ' |'+ strip(hAPsatz.Bezeichnung);
                    snr:= snr + 1;
                    fh1.Position:=SNr*Sizeof(hAPSatz);
                    fh1.Read(hAPSatz,Sizeof(hAPSatz));
                  End;
              end
            else
              Begin
                snr:= snr + 1;
                if APSatz.Einzelpreis <> 0 then
                  begin
                    APSatz.LaNummer := MerkArtNr;
                  end;
                fh1.Position:=SNr*Sizeof(hAPSatz);
                fh1.Read(hAPSatz,Sizeof(hAPSatz));
                while (hAPsatz.LaNummer = 0) and (hAPSatz.Einzelpreis = 0) and (DataSets > snr) do
                  begin
                    st:= st + ' |'+ strip(hAPsatz.Bezeichnung);
                    snr:= snr + 1;
                    fh1.Position:=SNr*Sizeof(hAPSatz);
                    fh1.Read(hAPSatz,Sizeof(hAPSatz));
                  end;
              End;
          finally
            Pos:= Pos + 1;
          end;
        end;{Auftragsposten_Verdichten}

    begin

      G189:= false;   //MD 12.09.2012 Die Gutschriftspositionen der Gutschrift 189 treten 64 mal auf. Diese Flagge soll das mehrfache Exportieren verhindern

      fn:=NormDirVz+OutputFolder+'AUFTRAG.CSV';
      try
        fs1:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs1:=nil;
      end;
      if fs1=nil then Exit;
      //Kopf der Datei
       CL(true,'Nummer         ',fs1);
       CL(true,'RechGut        ',fs1);
       CL(true,'Kuerzel        ',fs1);
       CL(true,'Aenderungsdat  ',fs1);
       CL(true,'KuNummer       ',fs1);
       CL(true,'KuName1        ',fs1);
       CL(true,'KuName2        ',fs1);
       CL(true,'KuStrasse      ',fs1);
       CL(true,'KuOrt          ',fs1);
       CL(true,'KuTelefon      ',fs1);
       CL(true,'LiNummer       ',fs1);
       CL(true,'LiName1        ',fs1);
       CL(true,'LiName2        ',fs1);
       CL(true,'LiStrasse      ',fs1);
       CL(true,'LiOrt          ',fs1);
       CL(true,'LiBemerk       ',fs1);
       CL(true,'KuLand         ',fs1);
       CL(true,'PreisTabelle   ',fs1);
       CL(true,'BestellDat     ',fs1);
       CL(true,'BestellName    ',fs1);
       CL(true,'BestellZeichen ',fs1);
       CL(true,'UnserZeichen   ',fs1);
       CL(true,'Termin         ',fs1);
       CL(true,'Fusstext       ',fs1);
       CL(true,'RechnungFlag   ',fs1);
       CL(true,'RechDat        ',fs1);
       CL(true,'RechnungNummer ',fs1);
       CL(true,'RechnungNetto0 ',fs1);
       CL(true,'RechnungNetto1 ',fs1);
       CL(true,'RechnungNetto2 ',fs1);
       CL(true,'RechnungNetto3 ',fs1);
       CL(true,'RechnungMwst1  ',fs1);
       CL(true,'RechnungMwst2  ',fs1);
       CL(true,'RechnungMwst2  ',fs1);
       CL(true,'RechnungBrutto1',fs1);
       CL(true,'RechnungBrutto2',fs1);
       CL(true,'RechnungBrutto3',fs1);
       CL(true,'RechnungMwstSatz1',fs1);
       CL(true,'RechnungMwstSatz2',fs1);
       CL(true,'RechnungMwstSatz2',fs1);
       CL(true,'Endbetrag      ',fs1);
       CL(true,'SkontoTage     ',fs1);
       CL(true,'SkontoProzent  ',fs1);
       CL(true,'NettoTage      ',fs1);
       CL(true,'SkontoZiel     ',fs1);
       CL(true,'SkontoAbzug    ',fs1);
       CL(true,'NettoZiel      ',fs1);
       CL(true,'Erledigt       ',fs1);
       CL(true,'FibuFertig     ',fs1);
       CL(true,'KuName3        ',fs1);
       CL(true,'Sprache        ',fs1);
       CL(true,'MwstKz         ',fs1);
       CL(true,'PaList01       ',fs1);
       CL(true,'PaList02       ',fs1);
       CL(true,'PaList03       ',fs1);
       CL(true,'PaList04       ',fs1);
       CL(true,'PaList05       ',fs1);
       CL(true,'PaList06       ',fs1);
       CL(true,'PaList07       ',fs1);
       CL(true,'PaList08       ',fs1);
       CL(true,'PaList09       ',fs1);
       CL(true,'PaList10       ',fs1);
       CL(true,'PaList11       ',fs1);
       CL(true,'PaList12       ',fs1);
       CL(true,'PaList13       ',fs1);
       CL(true,'PaList14       ',fs1);
       CL(true,'PaList15       ',fs1);
       CL(true,'PaList16       ',fs1);
       CL(true,'PaList17       ',fs1);
       CL(true,'PaList18       ',fs1);
       CL(true,'PaList19       ',fs1);
       CL(true,'PaList20       ',fs1);
       CL(true,'PaList21       ',fs1);
       CL(true,'PaList22       ',fs1);
       CL(true,'PaList23       ',fs1);
       CL(true,'PaList24       ',fs1);
       CL(true,'PaList25       ',fs1);
       CL(true,'PaList26       ',fs1);
       CL(true,'PaList27       ',fs1);
       CL(true,'PaList28       ',fs1);
       CL(true,'PaList29       ',fs1);
       CL(true,'PaList30       ',fs1);
       CL(true,'UmstId         ',fs1);
       CL(true,'AltRgKopf      ',fs1);
       CL(true,'LeistVonDat    ',fs1);
       CL(true,'LeistBisDat    ',fs1);
       CL(true,'UsdEurKurs     ',fs1);
       CL(true,'UsdEndbetrag   ',fs1);
       CL(true,'SammelKz       ',fs1);
       CL(False,'SammelRgNr     ',fs1);

      fn:=NormDirVz+OutputFolder+'AUFTRAGPOS.CSV';
      try
        fs2:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs2:=nil;
      end;
      if fs2=nil then Exit;
      // Kopf der Datei
      CL(true,'BelgNr         ',fs2);
      CL(true,'Pos            ',fs2);
      CL(true,'BelegArt       ',fs2);
      CL(true,'LaNummer       ',fs2);
      CL(true,'Bezeichnung    ',fs2);
      CL(true,'Menge          ',fs2);
      CL(true,'Einzelpreis    ',fs2);
      CL(true,'RabattPreis    ',fs2);
      CL(true,'GesamtNetto    ',fs2);
      CL(true,'MwstKz         ',fs2);
      CL(true,'GesamtBrutto   ',fs2);
      CL(true,'Einheit        ',fs2);
      CL(true,'BemerkungKennz ',fs2);
      CL(true,'RabattProzent  ',fs2);
      CL(true,'BiodataArbeit_ ',fs2);
      CL(true,'PaketFlag      ',fs2);
      CL(true,'StrukturKey    ',fs2);
      CL(true,'EinzelUsd      ',fs2);
      CL(False,'GesamtUsd      ',fs2);

      mJahr := YearOf(Now());
      for I  := mJahr-5 to mJahr do
        begin
          Trace('verarbeite Jahr '+stri(I));
          fh:=nil;
          fn:=NormDirVz+'LAFAKTU\R'+ Noblank(Stri(I))+ '\AUFTRAG'+'.DES'; //##
          if FileExists(fn)=true then fh:=TFileStream.Create(fn,fmOpenReadWrite or fmShareDenyNone);

          if fh <> nil
            then
              begin
                mx:=fh.Size div Sizeof(AufKopfSatz);
                snr:= 0;
                while (mx > 0) and (SNr < MX)  do
                  begin
                    Clear(AufKopfSatz,Sizeof(AufKopfSatz));
                    fh.Position:=SNr*Sizeof(AufKopfSatz);
                    fh.Read(AufKopfSatz,Sizeof(AufKopfSatz));
                    try
                      try
                        EntschluesselnBuf(AufKopfSatz,sizeOf(AufKopfSatz));
                        With AufKopfSatz do
                          if (Nummer <> 0) and (Nummer <= 1000000)
                            then
                              begin
                                 if (abs(Nummer) = 189) and (RechGut ='G') and (G189)
                                   then // Nix tun
                                   else
                                     begin
    //                                   Trace(RechGut + Stri(abs(nummer)) + ' Kopf');
                                         CL(true,Stri(abs(Nummer)),fs1);
                                         CL(true,RechGut,fs1);
                                         CL(true,Kuerzel,fs1);
                                         CL(true,DateTimeToStr(Aenderungsdat),fs1);
                                         CL(true,Stri(KuNummer),fs1);
                                         CL(true,KuName1,fs1);
                                         CL(true,KuName2,fs1);
                                         CL(true,KuStrasse,fs1);
                                         CL(true,KuOrt,fs1);
                                         CL(true,KuTelefon,fs1);
                                         CL(true,Stri(LiNummer),fs1);
                                         CL(true,LiName1,fs1);
                                         CL(true,LiName2,fs1);
                                         CL(true,LiStrasse,fs1);
                                         CL(true,LiOrt,fs1);
                                         GetStr(st, LiBemerk, SizeOf(LiBemerk));
                                         CL(true,st,fs1);
                                         CL(true,KuLand,fs1);
                                         CL(true,Stri(PreisTabelle),fs1);
                                         CL(true,DatumStri(BestellDat),fs1);
                                         CL(true,BestellName,fs1);
                                         CL(true,BestellZeichen,fs1);
                                         CL(true,UnserZeichen,fs1);
                                         CL(true,Termin,fs1);
                                         GetStr(st, Fusstext, SizeOf(Fusstext));
                                         CL(true,st,fs1);
                                         CL(true,Stri(RechnungFlag),fs1);
                                         CL(true,DatumStri(RechDat),fs1);
                                         CL(true,RechnungNummer,fs1);
                                         CL(true,Stri(RechnungNetto[0]),fs1);
                                         CL(true,Stri(RechnungNetto[1]),fs1);
                                         CL(true,Stri(RechnungNetto[2]),fs1);
                                         CL(true,Stri(RechnungNetto[3]),fs1);
                                         CL(true,Stri(RechnungMwst[1]),fs1);
                                         CL(true,Stri(RechnungMwst[2]),fs1);
                                         CL(true,Stri(RechnungMwst[3]),fs1);
                                         CL(true,Stri(RechnungBrutto[1]),fs1);
                                         CL(true,Stri(RechnungBrutto[2]),fs1);
                                         CL(true,Stri(RechnungBrutto[2]),fs1);
                                         CL(true,Rdm(RechnungMwstSatz[1]),fs1);
                                         CL(true,Rdm(RechnungMwstSatz[2]),fs1);
                                         CL(true,Rdm(RechnungMwstSatz[3]),fs1);
                                         CL(true,Rdm(Endbetrag),fs1);
                                         CL(true,Stri(SkontoTage),fs1);
                                         CL(true,Rdm(SkontoProzent),fs1);
                                         CL(true,Stri(NettoTage),fs1);
                                         CL(true,DatumStri(SkontoZiel),fs1);
                                         CL(true,Stri(SkontoAbzug),fs1);
                                         CL(true,DatumStri(NettoZiel),fs1);
                                         CL(true,Stri(Erledigt),fs1);
                                         CL(true,Stri(FibuFertig),fs1);
                                         CL(true,KuName3,fs1);
                                         CL(true,Stri(Sprache),fs1);
                                         CL(true,Stri(MwstKz),fs1);
                                         CL(true,Stri(PaList[1]),fs1);
                                         CL(true,Stri(PaList[2]),fs1);
                                         CL(true,Stri(PaList[3]),fs1);
                                         CL(true,Stri(PaList[4]),fs1);
                                         CL(true,Stri(PaList[5]),fs1);
                                         CL(true,Stri(PaList[6]),fs1);
                                         CL(true,Stri(PaList[7]),fs1);
                                         CL(true,Stri(PaList[8]),fs1);
                                         CL(true,Stri(PaList[9]),fs1);
                                         CL(true,Stri(PaList[10]),fs1);
                                         CL(true,Stri(PaList[11]),fs1);
                                         CL(true,Stri(PaList[12]),fs1);
                                         CL(true,Stri(PaList[13]),fs1);
                                         CL(true,Stri(PaList[14]),fs1);
                                         CL(true,Stri(PaList[15]),fs1);
                                         CL(true,Stri(PaList[16]),fs1);
                                         CL(true,Stri(PaList[17]),fs1);
                                         CL(true,Stri(PaList[18]),fs1);
                                         CL(true,Stri(PaList[19]),fs1);
                                         CL(true,Stri(PaList[20]),fs1);
                                         CL(true,UmstId,fs1);
                                         CL(true,Stri(AltRgKopf),fs1);
                                         CL(true,DatumStri(LeistVonDat),fs1);
                                         CL(true,DatumStri(LeistBisDat),fs1);
                                         CL(true,Rdm(UsdEurKurs),fs1);
                                         CL(true,Stri(UsdEndbetrag),fs1);
                                         CL(true,Stri(SammelKz),fs1);
                                         CL(False,Stri(SammelRgNr),fs1);

          //Nun die zugehörigen AufPos laden
                                     P:= 0;
                                     ArtNr:= 0;
                                     case RechGut of
                                       'R': Begin
                                              fh2:=nil;
                                              fn:=NormDirVz+'LAFAKTU\R'+ Noblank(Stri(I))+ '\R' + Noblank(Stri(abs(Nummer)))+'.DES'; //##
                                              if FileExists(fn)=true then fh2:=TFileStream.Create(fn,fmOpenReadWrite or fmShareDenyNone);
                                              if fh2 <> nil
                                                then
                                                  begin
    //                                                Trace('R' + Stri(abs(nummer)) + ' Pos');
                                                    mx1:=fh2.Size div Sizeof(AufPosSatz);
                                                    snr1:= 0;
                                                    while (mx1 > 0) and (SNr1 < MX1)  do
                                                      begin
                                                        Clear(AufPosSatz,Sizeof(AufPosSatz));
                                                        fh2.Position:=SNr1*Sizeof(AufPosSatz);
                                                        fh2.Read(AufPosSatz,Sizeof(AufPosSatz));
                                                        //  EntschluesselnBuf(AngPosSatz,sizeOf(AngPosSatz));
                                                        AuftragsPosten_Verdichten(fh2,AufPosSatz,P,SNr1,st, ArtNr, Mx1);
                                                        With AufPosSatz do
                                                          begin
                                                            if LaNummer > 0 then
                                                              Begin
                                                                  CL(true,Stri(abs(Nummer)),fs2);
                                                                  CL(true,Stri(P {SNr1+1}),fs2);
                                                                  CL(true,RechGut,fs2);
                                                                  CL(true,Stri(LaNummer),fs2);
                                                                  //GetStr(st, Bezeichnung, SizeOf(Bezeichnung));
                                                                  CL(true,#0 + st,fs2);
                                                                  CL(true,Rdm(Menge),fs2);
                                                                  //CL(true,Rdm(Einzelpreis/100),fs2);
                                                                  CL(true,Rdm(Einzelpreis),fs2);
                                                                  CL(true,Rdm(RabattPreis/100),fs2);
                                                                  CL(true,Rdm(GesamtNetto/100),fs2);
                                                                  CL(true,Stri(MwstKz),fs2);
                                                                  CL(true,Rdm(GesamtBrutto/100),fs2);
                                                                  CL(true,Einheit,fs2);
                                                                  CL(true,Stri(BemerkungKennz),fs2);
                                                                  CL(true,RDM(RabattProzentNeu),fs2);                       //MD 22.08.2012
                                                                  CL(true,Stri(BiodataArbeit_),fs2);
                                                                  CL(true,Stri(PaketFlag),fs2);
                                                                  CL(true,DecodeStruktur(StrukturKey, True),fs2);
                                                                  //CL(true,Rdm(EinzelUsd/100),fs2);
                                                                  CL(true,Rdm(EinzelUsd),fs2);
                                                                  CL(False,Rdm(GesamtUsd/100),fs2);
                                                              End;
                                                          end;
                                                        //snr1:=snr1 + 1;
                                                      end;
                                                  end;
                                              fh2.Free;
                                            End;
                                       'G': Begin
                                              fh2:=nil;
                                              fn:=NormDirVz+'LAFAKTU\R'+ Noblank(Stri(I))+ '\G' + Noblank(Stri(abs(Nummer)))+'.DES'; //##
                                              if FileExists(fn)=true then fh2:=TFileStream.Create(fn,fmOpenReadWrite or fmShareDenyNone);
                                              if fh2 <> nil
                                                then
                                                  begin
                                                    mx1:=fh2.Size div Sizeof(AufPosSatz);
                                                    snr1:= 0;
                                                    while (mx1 > 0) and (SNr1 < MX1)  do
                                                      begin
    //                                                    Trace('G' + Stri(abs(nummer)) + ' Pos');
                                                        Clear(AufPosSatz,Sizeof(AufPosSatz));
                                                        fh2.Position:=SNr1*Sizeof(AufPosSatz);
                                                        fh2.Read(AufPosSatz,Sizeof(AufPosSatz));
                                                        // EntschluesselnBuf(AngPosSatz,sizeOf(AngPosSatz));
                                                        AuftragsPosten_Verdichten(fh2,AufPosSatz,P,SNr1,st,ArtNr, Mx1);
                                                        With AufPosSatz do
                                                          begin
                                                            if LaNummer > 0 then
                                                              Begin
                                                                  CL(true,Stri(abs(Nummer)),fs2);
                                                                  CL(true,Stri(P{SNr1+1}),fs2);
                                                                  CL(true,RechGut,fs2);
                                                                  CL(true,Stri(LaNummer),fs2);
                                                                  //GetStr(st, Bezeichnung, SizeOf(Bezeichnung));
                                                                  CL(true,#0 + st,fs2);
                                                                  CL(true,Rdm(Menge),fs2);
                                                                  CL(true,Rdm(Einzelpreis/100),fs2);
                                                                  CL(true,Rdm(RabattPreis/100),fs2);
                                                                  CL(true,Rdm(GesamtNetto/100),fs2);
                                                                  CL(true,Stri(MwstKz),fs2);
                                                                  CL(true,Rdm(GesamtBrutto/100),fs2);
                                                                  CL(true,Einheit,fs2);
                                                                  CL(true,Stri(BemerkungKennz),fs2);
                                                                  CL(true,Rdm(RabattProzentNeu),fs2);                       //MD 22.08.2012
                                                                  CL(true,Stri(BiodataArbeit_),fs2);
                                                                  CL(true,Stri(PaketFlag),fs2);
                                                                  CL(true,DecodeStruktur(StrukturKey, True),fs2);
                                                                  CL(true,Rdm(EinzelUsd/100),fs2);
                                                                  CL(False,Rdm(GesamtUsd/100),fs2);
                                                              End;
                                                          end;
                                                        //snr1:=snr1 + 1;
                                                      end;
                                                  end;
                                              fh2.Free;
                                            End;
                                       else begin Trace(stri(Nummer)+' '+ rechGut + ' nicht gespeichert!'); end;
                                     end;{Case}
                                    end;
                              end;
                        finally
                          snr:= snr + 1;
                        end;
                      except
                        on E : Exception do
                        begin
                          trace(Format('AufKopfSatz: %d Exception: %s -- %s',[AufKopfSatz.Nummer,E.ClassName,E.Message]));
                        end;
                      end;
                      if (abs(AufKopfSatz.Nummer) = 189) and (AufKopfSatz.RechGut = 'G') then G189:= true;
                    end;
                end;
            fh.Free;
          end;

  //Aktuelle Auftragsdatei
          fh:=nil;
          fn:=NormDirVz+'LAFAKTU\R0\AUFTRAG'+'.DES'; //##
          if FileExists(fn)=true then fh:=TFileStream.Create(fn,fmOpenReadWrite or fmShareDenyNone);

          if fh <> nil
            then
              begin
                mx:=fh.Size div Sizeof(AufKopfSatz);
                snr:= 0;
                while (mx > 0) and (SNr <= MX)  do
                  begin
                    Clear(AufKopfSatz,Sizeof(AufKopfSatz));
                    fh.Position:=SNr*Sizeof(AufKopfSatz);
                    fh.Read(AufKopfSatz,Sizeof(AufKopfSatz));
                    try
                      try
                        EntschluesselnBuf(AufKopfSatz,sizeOf(AufKopfSatz));
                        With AufKopfSatz do
                          if (Nummer <> 0) and (Nummer <= 1000000)
                            then
                              begin
      //                             Trace(RechGut + Stri(abs(nummer)) + ' Kopf akt.');
                                   CL(true,Stri(Nummer),fs1);
                                   CL(true,RechGut,fs1);
                                   CL(true,Kuerzel,fs1);
                                   CL(true,DateTimeToStr(Aenderungsdat),fs1);
                                   CL(true,Stri(KuNummer),fs1);
                                   CL(true,KuName1,fs1);
                                   CL(true,KuName2,fs1);
                                   CL(true,KuStrasse,fs1);
                                   CL(true,KuOrt,fs1);
                                   CL(true,KuTelefon,fs1);
                                   CL(true,Stri(LiNummer),fs1);
                                   CL(true,LiName1,fs1);
                                   CL(true,LiName2,fs1);
                                   CL(true,LiStrasse,fs1);
                                   CL(true,LiOrt,fs1);
                                   GetStr(st, LiBemerk, SizeOf(LiBemerk));
                                   CL(true,st,fs1);
                                   CL(true,KuLand,fs1);
                                   CL(true,Stri(PreisTabelle),fs1);
                                   CL(true,DatumStri(BestellDat),fs1);
                                   CL(true,BestellName,fs1);
                                   CL(true,BestellZeichen,fs1);
                                   CL(true,UnserZeichen,fs1);
                                   CL(true,Termin,fs1);
                                   GetStr(st, Fusstext, SizeOf(Fusstext));
                                   CL(true,st,fs1);
                                   CL(true,Stri(RechnungFlag),fs1);
                                   CL(true,DatumStri(RechDat),fs1);
                                   CL(true,RechnungNummer,fs1);
                                   CL(true,Stri(RechnungNetto[0]),fs1);
                                   CL(true,Stri(RechnungNetto[1]),fs1);
                                   CL(true,Stri(RechnungNetto[2]),fs1);
                                   CL(true,Stri(RechnungNetto[3]),fs1);
                                   CL(true,Stri(RechnungMwst[1]),fs1);
                                   CL(true,Stri(RechnungMwst[2]),fs1);
                                   CL(true,Stri(RechnungMwst[3]),fs1);
                                   CL(true,Stri(RechnungBrutto[1]),fs1);
                                   CL(true,Stri(RechnungBrutto[2]),fs1);
                                   CL(true,Stri(RechnungBrutto[2]),fs1);
                                   CL(true,Rdm(RechnungMwstSatz[1]),fs1);
                                   CL(true,Rdm(RechnungMwstSatz[2]),fs1);
                                   CL(true,Rdm(RechnungMwstSatz[3]),fs1);
                                   CL(true,Rdm(Endbetrag),fs1);
                                   CL(true,Stri(SkontoTage),fs1);
                                   CL(true,Rdm(SkontoProzent),fs1);
                                   CL(true,Stri(NettoTage),fs1);
                                   CL(true,DatumStri(SkontoZiel),fs1);
                                   CL(true,Stri(SkontoAbzug),fs1);
                                   CL(true,DatumStri(NettoZiel),fs1);
                                   CL(true,Stri(Erledigt),fs1);
                                   CL(true,Stri(FibuFertig),fs1);
                                   CL(true,KuName3,fs1);
                                   CL(true,Stri(Sprache),fs1);
                                   CL(true,Stri(MwstKz),fs1);
                                   CL(true,Stri(PaList[1]),fs1);
                                   CL(true,Stri(PaList[2]),fs1);
                                   CL(true,Stri(PaList[3]),fs1);
                                   CL(true,Stri(PaList[4]),fs1);
                                   CL(true,Stri(PaList[5]),fs1);
                                   CL(true,Stri(PaList[6]),fs1);
                                   CL(true,Stri(PaList[7]),fs1);
                                   CL(true,Stri(PaList[8]),fs1);
                                   CL(true,Stri(PaList[9]),fs1);
                                   CL(true,Stri(PaList[10]),fs1);
                                   CL(true,Stri(PaList[11]),fs1);
                                   CL(true,Stri(PaList[12]),fs1);
                                   CL(true,Stri(PaList[13]),fs1);
                                   CL(true,Stri(PaList[14]),fs1);
                                   CL(true,Stri(PaList[15]),fs1);
                                   CL(true,Stri(PaList[16]),fs1);
                                   CL(true,Stri(PaList[17]),fs1);
                                   CL(true,Stri(PaList[18]),fs1);
                                   CL(true,Stri(PaList[19]),fs1);
                                   CL(true,Stri(PaList[20]),fs1);
                                   CL(true,Stri(PaList2[21]),fs1);
                                   CL(true,Stri(PaList2[22]),fs1);
                                   CL(true,Stri(PaList2[23]),fs1);
                                   CL(true,Stri(PaList2[24]),fs1);
                                   CL(true,Stri(PaList2[25]),fs1);
                                   CL(true,Stri(PaList2[26]),fs1);
                                   CL(true,Stri(PaList2[27]),fs1);
                                   CL(true,Stri(PaList2[28]),fs1);
                                   CL(true,Stri(PaList2[29]),fs1);
                                   CL(true,Stri(PaList2[30]),fs1);
                                   CL(true,UmstId,fs1);
                                   CL(true,Stri(AltRgKopf),fs1);
                                   CL(true,DatumStri(LeistVonDat),fs1);
                                   CL(true,DatumStri(LeistBisDat),fs1);
                                   CL(true,Rdm(UsdEurKurs),fs1);
                                   CL(true,Stri(UsdEndbetrag),fs1);
                                   CL(true,Stri(SammelKz),fs1);
                                   CL(False,Stri(SammelRgNr),fs1);

      //Nun die zugehörigen AufPos laden
                                 P:=0;
                                 ArtNr:= 0;
                                 case RechGut of
                                   'R': Begin
                                          fh2:=nil;
                                          fn:=NormDirVz+'LAFAKTU\R0\R' + Noblank(Stri(abs(Nummer)))+'.DES'; //##
                                          if FileExists(fn)=true then fh2:=TFileStream.Create(fn,fmOpenReadWrite or fmShareDenyNone);
                                          if fh2 <> nil
                                            then
                                              begin
      //                                          Trace('R' + Stri(abs(nummer)) + ' Pos akt');
                                                mx1:=fh2.Size div Sizeof(AufPosSatz);
                                                snr1:= 0;
                                                while (mx1 > 0) and (SNr1 < MX1)  do
                                                  begin
                                                    Clear(AufPosSatz,Sizeof(AufPosSatz));
                                                    fh2.Position:=SNr1*Sizeof(AufPosSatz);
                                                    fh2.Read(AufPosSatz,Sizeof(AufPosSatz));
                                                    AuftragsPosten_Verdichten(fh2,AufPosSatz,P,SNr1,st,ArtNr,Mx1);
                                                    //  EntschluesselnBuf(AngPosSatz,sizeOf(AngPosSatz));
                                                    With AufPosSatz do
                                                      begin
                                                        if LaNummer > 0 then
                                                          Begin
                                                            CL(true,Stri(Nummer),fs2);
                                                            CL(true,Stri(P{SNr1+1}),fs2);
                                                            CL(true,RechGut,fs2);
                                                            CL(true,Stri(LaNummer),fs2);
                                                            //GetStr(st, Bezeichnung, SizeOf(Bezeichnung));
                                                            CL(true,#0 + st,fs2);
                                                            CL(true,Rdm(Menge),fs2);
                                                            CL(true,Rdm(Einzelpreis/100),fs2);
                                                            CL(true,Rdm(RabattPreis/100),fs2);
                                                            CL(true,RDm(GesamtNetto/100),fs2);
                                                            CL(true,Stri(MwstKz),fs2);
                                                            CL(true,Rdm(GesamtBrutto/100),fs2);
                                                            CL(true,Einheit,fs2);
                                                            CL(true,Stri(BemerkungKennz),fs2);
                                                            CL(true,Rdm(RabattProzentNeu),fs2);                     //MD 22.08.2012
                                                            CL(true,Stri(BiodataArbeit_),fs2);
                                                            CL(true,Stri(PaketFlag),fs2);
                                                            CL(true,DecodeStruktur(StrukturKey, True),fs2);
                                                            CL(true,Rdm(EinzelUsd/100),fs2);
                                                            CL(False,Rdm(GesamtUsd/100),fs2);
                                                          End;
                                                      end;
                                                    //snr1:=snr1 + 1;
                                                  end;
                                              end;
                                          fh2.Free;
                                        End;
                                   'G': Begin
                                          fh2:=nil;
                                          fn:=NormDirVz+'LAFAKTU\R0\G' + Noblank(Stri(abs(Nummer)))+'.DES'; //##
                                          if FileExists(fn)=true then fh2:=TFileStream.Create(fn,fmOpenReadWrite or fmShareDenyNone);
                                          if fh2 <> nil
                                            then
                                              begin
                                                mx1:=fh2.Size div Sizeof(AufPosSatz);
                                                snr1:= 0;
      //                                          Trace('G' + Stri(abs(nummer)) + ' Pos akt.');
                                                while (mx1 > 0) and (SNr1 < MX1)  do
                                                  begin
                                                    Clear(AufPosSatz,Sizeof(AufPosSatz));
                                                    fh2.Position:=SNr1*Sizeof(AufPosSatz);
                                                    fh2.Read(AufPosSatz,Sizeof(AufPosSatz));
                                                    // EntschluesselnBuf(AngPosSatz,sizeOf(AngPosSatz));
                                                    AuftragsPosten_Verdichten(fh2,AufPosSatz,P,SNr1,st,ArtNr, MX1);
                                                    With AufPosSatz do
                                                      begin
                                                        if LaNummer > 0 then
                                                          Begin
                                                            CL(true,Stri(abs(Nummer)),fs2);
                                                            CL(true,Stri(P{SNr1+1}),fs2);
                                                            CL(true,RechGut,fs2);
                                                            CL(true,Stri(LaNummer),fs2);
                                                            //GetStr(st, Bezeichnung, SizeOf(Bezeichnung));
                                                            CL(true,#0 + st,fs2);
                                                            CL(true,Rdm(Menge),fs2);
                                                            CL(true,Rdm(Einzelpreis/100),fs2);
                                                            CL(true,Rdm(RabattPreis/100),fs2);
                                                            CL(true,Rdm(GesamtNetto/100),fs2);
                                                            CL(true,Stri(MwstKz),fs2);
                                                            CL(true,Rdm(GesamtBrutto/100),fs2);
                                                            CL(true,Einheit,fs2);
                                                            CL(true,Stri(BemerkungKennz),fs2);
                                                            CL(true,Rdm(RabattProzentNeu),fs2);             //MD 22.08.2012
                                                            CL(true,Stri(BiodataArbeit_),fs2);
                                                            CL(true,Stri(PaketFlag),fs2);
                                                            CL(true,DecodeStruktur(StrukturKey, True),fs2);
                                                            CL(true,Rdm(EinzelUsd/100),fs2);
                                                            CL(False,Rdm(GesamtUsd/100),fs2);
                                                          End;
                                                      end;
                                                    //snr1:=snr1 + 1;
                                                  end;
                                              end;
                                          fh2.Free;
                                        End;
                                   else begin Trace(stri(Nummer)+' '+ rechGut + ' nicht gespeichert!'); end;
                                 end;{Case}
                              end;
                      finally
                        snr:=snr + 1;
                      end;
                    except
                      on E : Exception do
                      begin
                        trace(Format('G) AufPosSatz -> Auftrag-Nr: %d LaNummer: %d -- Exception: %s -- %s',[AufKopfSatz.Nummer,AufPosSatz.LaNummer,E.ClassName,E.Message]));
                      end;
                    end;
                end;
            end;
        fh.Free;
      fs1.free;
      fs2.free;
    end;
//Ende ExportAuftragsdatei

    procedure ExportProformadatei(var fs1, fs2: TFilestream);
    var fn: string;
        fh, fh2: TFilestream;
        AufKopfSatz: AuftragType;
        AufPosSatz: AuftragPostenType;
        I, P, mx, mx1, snr, snr1, MerkArtNr : integer;
        st: astring;

        procedure Auftragsposten_Verdichten(var fh1:TFilestream; var APSatz:AuftragPostenType; var Pos:integer; var snr:integer; var st:astring; var MerkArtNr:integer; DataSets: Integer);
        var hAPSatz: AuftragPostenType;

        begin {Auftragsposten_Verdichten}
          st:= strip(APSatz.Bezeichnung);
          try
            if APsatz.LaNummer <> 0 then
              begin
                MerkArtNr:= APSatz.LaNummer;
                snr:= snr + 1;
                fh1.Position:=SNr*Sizeof(hAPSatz);
                fh1.Read(hAPSatz,Sizeof(hAPSatz));
                while (hAPsatz.LaNummer = 0) and (hAPSatz.Einzelpreis = 0) and (DataSets > snr) do
                  begin
                    st:= st + ' |'+ strip(hAPsatz.Bezeichnung);
                    snr:= snr + 1;
                    fh1.Position:=SNr*Sizeof(hAPSatz);
                    fh1.Read(hAPSatz,Sizeof(hAPSatz));
                  End;
              end
            else
              Begin
                snr:= snr + 1;
                if APSatz.Einzelpreis <> 0 then
                  begin
                    APSatz.LaNummer := MerkArtNr;
                  end;
                fh1.Position:=SNr*Sizeof(hAPSatz);
                fh1.Read(hAPSatz,Sizeof(hAPSatz));
                while (hAPsatz.LaNummer = 0) and (hAPSatz.Einzelpreis = 0) and (DataSets > snr) do
                  begin
                    st:= st + ' |'+ strip(hAPsatz.Bezeichnung);
                    snr:= snr + 1;
                    fh1.Position:=SNr*Sizeof(hAPSatz);
                    fh1.Read(hAPSatz,Sizeof(hAPSatz));
                  end;
              End;
          finally
            Pos:= Pos + 1;
          end;
        end;{Auftragsposten_Verdichten}

    begin
      fn:=NormDirVz+OutputFolder+'PROFORMA.CSV';
      try
        fs1:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs1:=nil;
      end;
      if fs1=nil then Exit;
      //Kopf der Datei
       CL(true,'Nummer         ',fs1);
       CL(true,'RechGut        ',fs1);
       CL(true,'Kuerzel        ',fs1);
       CL(true,'Aenderungsdat  ',fs1);
       CL(true,'KuNummer       ',fs1);
       CL(true,'KuName1        ',fs1);
       CL(true,'KuName2        ',fs1);
       CL(true,'KuStrasse      ',fs1);
       CL(true,'KuOrt          ',fs1);
       CL(true,'KuTelefon      ',fs1);
       CL(true,'LiNummer       ',fs1);
       CL(true,'LiName1        ',fs1);
       CL(true,'LiName2        ',fs1);
       CL(true,'LiStrasse      ',fs1);
       CL(true,'LiOrt          ',fs1);
       CL(true,'LiBemerk       ',fs1);
       CL(true,'KuLand         ',fs1);
       CL(true,'PreisTabelle   ',fs1);
       CL(true,'BestellDat     ',fs1);
       CL(true,'BestellName    ',fs1);
       CL(true,'BestellZeichen ',fs1);
       CL(true,'UnserZeichen   ',fs1);
       CL(true,'Termin         ',fs1);
       CL(true,'Fusstext       ',fs1);
       CL(true,'RechnungFlag   ',fs1);
       CL(true,'RechDat        ',fs1);
       CL(true,'RechnungNummer ',fs1);
       CL(true,'RechnungNetto0 ',fs1);
       CL(true,'RechnungNetto1 ',fs1);
       CL(true,'RechnungNetto2 ',fs1);
       CL(true,'RechnungNetto3 ',fs1);
       CL(true,'RechnungMwst1  ',fs1);
       CL(true,'RechnungMwst2  ',fs1);
       CL(true,'RechnungMwst2  ',fs1);
       CL(true,'RechnungBrutto1',fs1);
       CL(true,'RechnungBrutto2',fs1);
       CL(true,'RechnungBrutto3',fs1);
       CL(true,'RechnungMwstSatz1',fs1);
       CL(true,'RechnungMwstSatz2',fs1);
       CL(true,'RechnungMwstSatz2',fs1);
       CL(true,'Endbetrag      ',fs1);
       CL(true,'SkontoTage     ',fs1);
       CL(true,'SkontoProzent  ',fs1);
       CL(true,'NettoTage      ',fs1);
       CL(true,'SkontoZiel     ',fs1);
       CL(true,'SkontoAbzug    ',fs1);
       CL(true,'NettoZiel      ',fs1);
       CL(true,'Erledigt       ',fs1);
       CL(true,'FibuFertig     ',fs1);
       CL(true,'KuName3        ',fs1);
       CL(true,'Sprache        ',fs1);
       CL(true,'MwstKz         ',fs1);
       CL(true,'PaList01       ',fs1);
       CL(true,'PaList02       ',fs1);
       CL(true,'PaList03       ',fs1);
       CL(true,'PaList04       ',fs1);
       CL(true,'PaList05       ',fs1);
       CL(true,'PaList06       ',fs1);
       CL(true,'PaList07       ',fs1);
       CL(true,'PaList08       ',fs1);
       CL(true,'PaList09       ',fs1);
       CL(true,'PaList10       ',fs1);
       CL(true,'PaList11       ',fs1);
       CL(true,'PaList12       ',fs1);
       CL(true,'PaList13       ',fs1);
       CL(true,'PaList14       ',fs1);
       CL(true,'PaList15       ',fs1);
       CL(true,'PaList16       ',fs1);
       CL(true,'PaList17       ',fs1);
       CL(true,'PaList18       ',fs1);
       CL(true,'PaList19       ',fs1);
       CL(true,'PaList20       ',fs1);
       CL(true,'UmstId         ',fs1);
       CL(true,'AltRgKopf      ',fs1);
       CL(true,'LeistVonDat    ',fs1);
       CL(true,'LeistBisDat    ',fs1);
       CL(true,'UsdEurKurs     ',fs1);
       CL(true,'UsdEndbetrag   ',fs1);
       CL(true,'SammelKz       ',fs1);
       CL(False,'SammelRgNr     ',fs1);

      fn:=NormDirVz+OutputFolder+'PROFORMAPOS.CSV';
      try
        fs2:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs2:=nil;
      end;
      if fs2=nil then Exit;
      // Kopf der Datei
      CL(true,'BelgNr         ',fs2);
      CL(true,'Pos            ',fs2);
      CL(true,'BelegArt       ',fs2);
      CL(true,'LaNummer       ',fs2);
      CL(true,'Bezeichnung    ',fs2);
      CL(true,'Menge          ',fs2);
      CL(true,'Einzelpreis    ',fs2);
      CL(true,'RabattPreis    ',fs2);
      CL(true,'GesamtNetto    ',fs2);
      CL(true,'MwstKz         ',fs2);
      CL(true,'GesamtBrutto   ',fs2);
      CL(true,'Einheit        ',fs2);
      CL(true,'BemerkungKennz ',fs2);
      CL(true,'RabattProzent  ',fs2);
      CL(true,'BiodataArbeit_ ',fs2);
      CL(true,'PaketFlag      ',fs2);
      CL(true,'StrukturKey    ',fs2);
      CL(true,'EinzelUsd      ',fs2);
      CL(False,'GesamtUsd      ',fs2);

//      for I  := 2004 to 2013 do
      for I  := 2010 to YearOf(now()) do
        begin
          //Trace('verarbeite Jahr '+stri(I));
          fh:=nil;
          fn:=NormDirVz+'LAFAKTU\R'+ Noblank(Stri(I))+ '\PROFORMA'+'.DES'; //##
          if FileExists(fn)=true then fh:=TFileStream.Create(fn,fmOpenReadWrite or fmShareDenyNone);

          if fh <> nil
            then
              begin
                mx:=fh.Size div Sizeof(AufKopfSatz);
                snr:= 0;
                while (mx > 0) and (SNr < MX)  do
                  begin
                    Clear(AufKopfSatz,Sizeof(AufKopfSatz));
                    fh.Position:=SNr*Sizeof(AufKopfSatz);
                    fh.Read(AufKopfSatz,Sizeof(AufKopfSatz));
                    EntschluesselnBuf(AufKopfSatz,sizeOf(AufKopfSatz));
                    try
                      try
                        With AufKopfSatz do
                          if (Nummer <> 0) and (Nummer <= 1000000)
                            then
                              begin
                                 CL(true,Stri(abs(Nummer)),fs1);
                                 CL(true,RechGut,fs1);
                                 CL(true,Kuerzel,fs1);
                                 CL(true,DateTimeToStr(Aenderungsdat),fs1);
                                 CL(true,Stri(KuNummer),fs1);
                                 CL(true,KuName1,fs1);
                                 CL(true,KuName2,fs1);
                                 CL(true,KuStrasse,fs1);
                                 CL(true,KuOrt,fs1);
                                 CL(true,KuTelefon,fs1);
                                 CL(true,Stri(LiNummer),fs1);
                                 CL(true,LiName1,fs1);
                                 CL(true,LiName2,fs1);
                                 CL(true,LiStrasse,fs1);
                                 CL(true,LiOrt,fs1);
                                 GetStr(st, LiBemerk, SizeOf(LiBemerk));
                                 CL(true,st,fs1);
                                 CL(true,KuLand,fs1);
                                 CL(true,Stri(PreisTabelle),fs1);
                                 CL(true,DatumStri(BestellDat),fs1);
                                 CL(true,BestellName,fs1);
                                 CL(true,BestellZeichen,fs1);
                                 CL(true,UnserZeichen,fs1);
                                 CL(true,Termin,fs1);
                                 GetStr(st, Fusstext, SizeOf(Fusstext));
                                 CL(true,st,fs1);
                                 CL(true,Stri(RechnungFlag),fs1);
                                 CL(true,DatumStri(RechDat),fs1);
                                 CL(true,RechnungNummer,fs1);
                                 CL(true,Stri(RechnungNetto[0]),fs1);
                                 CL(true,Stri(RechnungNetto[1]),fs1);
                                 CL(true,Stri(RechnungNetto[2]),fs1);
                                 CL(true,Stri(RechnungNetto[3]),fs1);
                                 CL(true,Stri(RechnungMwst[1]),fs1);
                                 CL(true,Stri(RechnungMwst[2]),fs1);
                                 CL(true,Stri(RechnungMwst[3]),fs1);
                                 CL(true,Stri(RechnungBrutto[1]),fs1);
                                 CL(true,Stri(RechnungBrutto[2]),fs1);
                                 CL(true,Stri(RechnungBrutto[2]),fs1);
                                 CL(true,Rdm(RechnungMwstSatz[1]),fs1);
                                 CL(true,Rdm(RechnungMwstSatz[2]),fs1);
                                 CL(true,Rdm(RechnungMwstSatz[3]),fs1);
                                 CL(true,Rdm(Endbetrag),fs1);
                                 CL(true,Stri(SkontoTage),fs1);
                                 CL(true,Rdm(SkontoProzent),fs1);
                                 CL(true,Stri(NettoTage),fs1);
                                 CL(true,DatumStri(SkontoZiel),fs1);
                                 CL(true,Stri(SkontoAbzug),fs1);
                                 CL(true,DatumStri(NettoZiel),fs1);
                                 CL(true,Stri(Erledigt),fs1);
                                 CL(true,Stri(FibuFertig),fs1);
                                 CL(true,KuName3,fs1);
                                 CL(true,Stri(Sprache),fs1);
                                 CL(true,Stri(MwstKz),fs1);
                                 CL(true,Stri(PaList[1]),fs1);
                                 CL(true,Stri(PaList[2]),fs1);
                                 CL(true,Stri(PaList[3]),fs1);
                                 CL(true,Stri(PaList[4]),fs1);
                                 CL(true,Stri(PaList[5]),fs1);
                                 CL(true,Stri(PaList[6]),fs1);
                                 CL(true,Stri(PaList[7]),fs1);
                                 CL(true,Stri(PaList[8]),fs1);
                                 CL(true,Stri(PaList[9]),fs1);
                                 CL(true,Stri(PaList[10]),fs1);
                                 CL(true,Stri(PaList[11]),fs1);
                                 CL(true,Stri(PaList[12]),fs1);
                                 CL(true,Stri(PaList[13]),fs1);
                                 CL(true,Stri(PaList[14]),fs1);
                                 CL(true,Stri(PaList[15]),fs1);
                                 CL(true,Stri(PaList[16]),fs1);
                                 CL(true,Stri(PaList[17]),fs1);
                                 CL(true,Stri(PaList[18]),fs1);
                                 CL(true,Stri(PaList[19]),fs1);
                                 CL(true,Stri(PaList[20]),fs1);
                                 CL(true,UmstId,fs1);
                                 CL(true,Stri(AltRgKopf),fs1);
                                 CL(true,DatumStri(LeistVonDat),fs1);
                                 CL(true,DatumStri(LeistBisDat),fs1);
                                 CL(true,Rdm(UsdEurKurs),fs1);
                                 CL(true,Stri(UsdEndbetrag),fs1);
                                 CL(true,Stri(SammelKz),fs1);
                                 CL(False,Stri(SammelRgNr),fs1);

    //Nun die zugehörigen AufPos laden
                               P:= 0;
                               MerKArtNr := 0;
                               case RechGut of
                                 'P': Begin
                                        fh2:=nil;
                                        fn:=NormDirVz+'LAFAKTU\R'+ Noblank(Stri(I))+ '\P' + Noblank(Stri(abs(Nummer)))+'.DES'; //##
                                        if FileExists(fn)=true then fh2:=TFileStream.Create(fn,fmOpenReadWrite or fmShareDenyNone);
                                        if fh2 <> nil
                                          then
                                            begin
                                              mx1:=fh2.Size div Sizeof(AufPosSatz);
                                              snr1:= 0;
                                              while (mx1 > 0) and (SNr1 < MX1)  do
                                                begin
                                                  Clear(AufPosSatz,Sizeof(AufPosSatz));
                                                  fh2.Position:=SNr1*Sizeof(AufPosSatz);
                                                  fh2.Read(AufPosSatz,Sizeof(AufPosSatz));
                                                  //  EntschluesselnBuf(AngPosSatz,sizeOf(AngPosSatz));
                                                    AuftragsPosten_Verdichten(fh2,AufPosSatz,P,SNr1,st, MerKArtNr, MX1);
                                                    With AufPosSatz do
                                                      begin
                                                        if LaNummer > 0 then
                                                          Begin
                                                            CL(true,Stri(abs(Nummer)),fs2);
                                                            CL(true,Stri(P{SNr1+1}),fs2);
                                                            CL(true,RechGut,fs2);
                                                            CL(true,Stri(LaNummer),fs2);
                                                            //GetStr(st, Bezeichnung, SizeOf(Bezeichnung));
                                                            CL(true,#0 + st,fs2);
                                                            CL(true,Rdm(Menge),fs2);
                                                            CL(true,Rdm(Einzelpreis/100),fs2);
                                                            CL(true,Rdm(RabattPreis/100),fs2);              //MD 22.08.2012
                                                            CL(true,Rdm(GesamtNetto/100),fs2);
                                                            CL(true,Stri(MwstKz),fs2);
                                                            CL(true,Rdm(GesamtBrutto/100),fs2);
                                                            CL(true,Einheit,fs2);
                                                            CL(true,Stri(BemerkungKennz),fs2);
                                                            CL(true,Rdm(RabattProzentNeu),fs2);          //MD 22.08.2012
                                                            CL(true,Stri(BiodataArbeit_),fs2);
                                                            CL(true,Stri(PaketFlag),fs2);
                                                            CL(true,DecodeStruktur(StrukturKey, True),fs2);
                                                            CL(true,Rdm(EinzelUsd/100),fs2);
                                                            CL(False,Rdm(GesamtUsd/100),fs2);
                                                          End;
                                                      end;
    //                                              snr1:=snr1 + 1;
                                                end;
                                            end;
                                        fh2.Free;
                                      End;
                                 'H': Begin
                                        fh2:=nil;
                                        fn:=NormDirVz+'LAFAKTU\R'+ Noblank(Stri(I))+ '\H' + Noblank(Stri(abs(Nummer)))+'.DES'; //##
                                        if FileExists(fn)=true then fh2:=TFileStream.Create(fn,fmOpenReadWrite or fmShareDenyNone);
                                        if fh2 <> nil
                                          then
                                            begin
                                              mx1:=fh2.Size div Sizeof(AufPosSatz);
                                              snr1:= 0;
                                              while (mx1 > 0) and (SNr1 < MX1)  do
                                                begin
                                                  Clear(AufPosSatz,Sizeof(AufPosSatz));
                                                  fh2.Position:=SNr1*Sizeof(AufPosSatz);
                                                  fh2.Read(AufPosSatz,Sizeof(AufPosSatz));
                                                  // EntschluesselnBuf(AngPosSatz,sizeOf(AngPosSatz));
                                                  AuftragsPosten_Verdichten(fh2,AufPosSatz,P,SNr1,st, MerkArtNr, mx1);
                                                  With AufPosSatz Do
                                                    begin
                                                    if LaNummer > 0 then
                                                      Begin
                                                        CL(true,Stri(abs(Nummer)),fs2);
                                                        CL(true,Stri(P{SNr1+1}),fs2);
                                                        CL(true,RechGut,fs2);
                                                        CL(true,Stri(LaNummer),fs2);
                                                        //GetStr(st, Bezeichnung, SizeOf(Bezeichnung));
                                                        CL(true,#0 + st,fs2);
                                                        CL(true,Rdm(Menge),fs2);
                                                        CL(true,Rdm(Einzelpreis/100),fs2);
                                                        CL(true,Rdm(RabattPreis/100),fs2);         //MD 22.08.2012
                                                        CL(true,Rdm(GesamtNetto/100),fs2);
                                                        CL(true,Stri(MwstKz),fs2);
                                                        CL(true,Rdm(GesamtBrutto/100),fs2);
                                                        CL(true,Einheit,fs2);
                                                        CL(true,Stri(BemerkungKennz),fs2);
                                                        CL(true,Rdm(RabattProzentNeu),fs2);    //MD 22.08.2012
                                                        CL(true,Stri(BiodataArbeit_),fs2);
                                                        CL(true,Stri(PaketFlag),fs2);
                                                        CL(true,DecodeStruktur(StrukturKey, True),fs2);
                                                        CL(true,Rdm(EinzelUsd/100),fs2);
                                                        CL(False,Rdm(GesamtUsd/100),fs2);
                                                      End;
                                                    end;
                                                  //snr1:=snr1 + 1;
                                                end;
                                            end;
                                        fh2.Free;
                                      End;
                                 else begin Trace(stri(Nummer)+' '+ rechGut + ' nicht gespeichert!'); end;
                               end;{Case}
                              end;
                      finally
                        snr:= snr + 1;
                      end;
                    except
                      on E : Exception do
                      begin
                        trace(Format('AufKopfSatz -> Auftrag-Nr: %d -- Exception: %s -- %s',[AufKopfSatz.Nummer,E.ClassName,E.Message]));
                      end;
                    end;
                  end;
              end;
          fh.Free;
        end;

      fs1.free;
      fs2.free;
    end;
//Ende ExportProformadatei

    procedure ExportPCListe(var fs1: TFilestream);
    var fn: string;
        PCListeSatz:PCListeType;
        Sn, mx: integer;
        fh: TFilestream;
    begin
      fn:=NormDirVz+OutputFolder+'PCLISTE.CSV';
      try
        fs1:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
      except
        fs1:=nil;
      end;
      if fs1=nil then Exit;
      //Kopf der Datei
      CL(true,'PC-Nr          ',fs1);
      CL(true,'In Benutzung   ',fs1);
      CL(true,'Programm       ',fs1);
      CL(true,'PC-Name        ',fs1);
      CL(False,'Benutzer      ',fs1);

      fh:=nil;
          fn:=NormDirVz+'NETSUB\NETPCVZ.NES';
          if FileExists(fn)=true then fh:=TFileStream.Create(fn,fmOpenReadWrite or fmShareDenyNone);

          if fh <> nil
            then
              begin
                mx:=fh.Size div Sizeof(PCListeSatz);
                sn:= 0;
                while (mx > 0) and (SN < MX)  do
                  begin
                    Clear(PCLISTESatz,Sizeof(PCListeSatz));
                    fh.Position:=SN*Sizeof(PCListeSatz);
                    fh.Read(PCListeSatz,Sizeof(PCListeSatz));
                    with PCListesatz do
                      begin
                        CL(true,Stri(sn+1),fs1);
                        CL(true,Stri(belegt),fs1);
                        CL(true,Stri(PrgKennung),fs1);
                        CL(true,Name,fs1);
                        CL(False,Mitarb,fs1);
                      end;
                    sn:= sn + 1;
                  end;
             end;
    fh.Free;
    fs1.free;
    end;
//Ende ExportPCListe

    procedure check2Reorganize;

    var Stl : TStringlist;
        jj : integer;
    begin
      Stl:=TStringlist.Create;
      try
        GetAktivePCliste(Stl);
        //  Falls jemand drin in LaDIS / LaFAKTU ist, dann keine Reorganisierung.
        if Stl.Count < 2 then
        begin
          Trace('Reorganisation');
          Reorganisieren(gProgrammStartZeitpunkt,
                         false,
                         True,
                         True,
                         nil // TMessageReceiverPrc
                         );
        end
        else begin
          Trace('Keine Reorganisation, weil die drin sind:');
          for jj := 0 to (Stl.Count-1) do Trace(Stl[jj]);
        end;
      finally
        Stl.Free;
      end;
    end;
var
  mSplit : TStringlist;
  i : integer;
Begin
  if EXPORT_SQLSRV                                                              //XF 14.04.2016
    then OutputFolder:='EXPORT_SQLSRV\'
    else OutputFolder:='EXPORT\';

  // MS 24.06.2020
  // Neuer Parameter "/Jahr=XXXX" in "ParamStr" bestimmt, ab welchen Jahr die Daten in die SQL-DB exportiert werden.
  // Default ist 2011
  mVonJahr := 2011;
  for I := 1 to ParamCount do
  begin
    if (Pos('/Jahr', Paramstr(i)) > 0) then
    begin
      mSplit := TStringlist.Create;
      try
        mSplit.Delimiter := '=';
        mSplit.DelimitedText := Paramstr(i);
        if(mSplit.Count > 1)then
        begin
          // Es wird nicht vor 2011 exportiert.
          mVonJahr := Max(mVonJahr, ValI(mSplit[1]));
        end;
      finally
        mSplit.Free;
      end;
      break;
    end;
  end;

  //
  // Testen ob jemanden LaDIS nutz.
  ////// check2Reorganize;
  //
  Trace('Beginn Export');
  //
  ExportProben(fs1,fs2,fs3,fs4, fs5);
  Trace('Export Proben beendet ');
  ExportPruef(fs1,fs2);
  Trace('Export Prüfsätze beendet');
  ExportAna(fs1, fs2);
  Trace('Export Analysen beendet');
  ExportKunden(fs1, fs2, fs4);
  Trace('Export Kundendaten beendet');
  ExportLieferanten(fs1, fs2);
  Trace('Export Lieferantendaten beendet');
  ExportFaktur(fs1);
  Trace('Export Fakturadaten beendet');
  ExportStruktur(fs1);
  Trace('Export Strukturdaten beendet');
  ExportErgebnis(fs1);
  Trace('Export Egebnisdaten beendet');
  ExportErgebnis_2015(fs1);
  Trace('Export Egebnisdaten 2015 beendet');
  ExportErgebnisText(fs1);
  Trace('Export Egebnistexte beendet');
  ExportErgebnisText_2015(fs1);
  Trace('Export Egebnistexte 2015 beendet');
  ExportPakete(fs1, fs2);
  Trace('Export Pakete beendet');
  ExportMethoden(fs1);
  Trace('Export Methoden beendet');
  ExportFixPara(fs1);
  Trace('Export FixPara beendet');
  ExportVarPara(fs1);
  Trace('Export VarPara beendet');
  ExportWerPara(fs1);
  Trace('Export WerPara beendet');
  ExportZuText(fs1);
  Trace('Export Zusatztexte beendet');
  ExportZugriff(fs1, fs2);
  Trace('Export Zugriff beendet');
  ExportAngebote(fs1, fs2);
  Trace('Export Angebote beendet');

  //
  //XF 17.09.2014 Beginn ---> Nur am Wochenende...
  //Trace('Heute ist «DayOfTheWeek»='+stri(DayOfTheWeek(Now))+'.');
  //if DayOfTheWeek(Now) > 4 then
  //begin
    ExportAuftragsdatei(fs1,fs2);
    Trace('Export Auftragsdatei beendet');
    ExportProformadatei(fs1,fs2);
    Trace('Export Proformadatei beendet');
  //end
  //else
  //  Trace('Kein export von Auftragsdatei und Proformadatei');
  //XF 17.09.2014 Ende ---> Nur am Wochenende...
  //
  ExportPCListe(fs1);
  Trace('Export PCListe beendet');
  Trace('Ende Export');
end;
//MD 19.04.2012 Ende

//MD 03.09.2013 Beginn
Procedure TMain.FTP_Hochladen;
var KuSatz:  KundenType;
    KNr, sn, PSNr, mj,
    Vonmj, Bismj, i: Integer;
    Pisatz: Probentype;
    PBSatz: Prueftype;
    found:  Boolean;
    Fs1:    TFilestream;
    st:     AnsiString;
    AnalyseSatz: AnalyseType;
    StartDatum: Word;
    SampleID: String;
    SampleDescription: String;
    SampleArrivalDate: String;
    OrderArrivalDate: String;
    SampleReportNo: String;
    LocalPath: String;
    IdFTP1: TIdFTP;

    procedure cl(more:boolean; st:ansistring; var fs:TFilestream);
    var i : integer;
    begin {CL}
      repeat
        i:=Pos('"',st);
//        if i>0 then st[i]:=#39;
        if i>0 then st[i]:=' ';
      until i=0;
      repeat
        i:=Pos(#13,st);
        if i>0 then st[i]:='/';
      until i=0;
      if Pos(';',st) > 0 then st:='"'+st+'"';             //MD 19.04.2012 Falls Semikolon im Text, Text in "" einschließen
      if (Pos(',',st) > 0) and not(Pos('"',st) > 0) then st:='"'+st+'"';
      if (Pos(#0,st)>0) and not(Pos('"',st) > 0) then st:='"'+st+'"';           //MD 12.06.2012 Das Null- Zeichen als Flagge für Text in "" einschließen

      st:=NoNull(st);
//      if more then st:=st+',' else st:=st+#13#10;       //MD 14.10.2011 kein Komma sondern Semikolon
      if more then st:=st+';' else st:=st+#13#10;
      fs.Write(st[1],Length(st));
    end; {CL}

begin {FTP_Hochlanden}
  Trace('FTP gestartet');
  IdFTP1:= nil;
  Try
    idftp1:=TIdFTP.Create(nil);
    IdFTP1.Host := 'ftp.intertek.de';
    IdFtp1.Username := 'bremen-root';
    IdFtp1.Password := 'BRE2013ftp!';
    IdFtp1.Connect;
  except
    Trace('FTPConnection fehlgeschlagen !');
    if assigned(idftp1) then idFtp1.Free;
    exit;
  end;
  StartDatum:= Datumvali(Datum) - 14;
  while DatumTest(DatumStri(Startdatum)) = 0 do Startdatum:= Startdatum - 1;              //Datum für ältetste Probe festlegen
  Vonmj:= GetMJausDat(Datumvali(Datum) - 90);
  Bismj:= GetMJausDat(Datumvali(Datum));
  KundenNrVz.Firstint(knr,sn,found);

  //XF 17.09.2014 Beginn ---
  if found
    then
      Trace('FTP KundenNrVz found')
    else
      Trace('FTP KundenNrVz NOT found');
  //XF 17.09.2014 Ende ---

  while found do
        begin
          LoadKunde(sn,KuSatz);
          With KuSatz do
            if (Length(Strip(FTPVerz)) > 2) and (Nummer > 0) and (Sperrflag <> 1)
              then
                begin
//                  KNr:= Nummer;
                  //LocalPath:=NormDirVz+'FTP\SS' + Strip(KKuerzel) + '.CSV';
                  LocalPath:=NormDirVz+'FTP\SS' + Replace(Strip(KKuerzel),' ','_',[rfReplaceAll]) + '.CSV'; //XF 15.07.2015
                  //
                  try
                    fs1:=TFilestream.Create(LocalPath,fmCreate or fmShareExclusive);
                  except
                    fs1:=nil;
                  end;
                  if fs1<>nil
                    then
                      begin
                        //Kopf der Datei
                        CL(true,'Sample ID',fs1);
                        CL(true,'Sample description / Lot No',fs1);
                        CL(true,'Sample arrival date',fs1);
                        CL(true,'Order confirmation no',fs1);
                        CL(true,'Order Arrival Date',fs1);
                        CL(true,'Purchase order no',fs1);
                        CL(true,'Test name',fs1);
                        CL(true,'Test Status',fs1);
                        CL(true,'Sample report no',fs1);
                        CL(false,'Test result',fs1);

                        For mj:=Vonmj to Bismj Do
                        //Probensatz laden
                          begin
                            if ArchivExists(mj)
                              then
                                begin
                                  OpenArchiv(mj);
                                  ArProbPiVz.FirstStr(st,Psnr,found);
                                  while found do
                                    begin
                                      LoadArProbe(Psnr,PiSatz);
                                      With PiSatz do
                                        begin
                                          if ((Kundennummer0 = Knr) or (Kundennummer1 = Knr) or (Kundennummer2 = Knr))
                                            then
                                              begin
                                                if PiDAT >= Startdatum
                                                  then
                                                    begin
                                                      SampleID:= GetPiKey(PIDat,PILfd);
                                                      SampleDescription:= Strip(Charge1) + ' ' + strip(Charge2);
                                                      SampleArrivalDate:= MakeUniDate(DatumStri(ProbenEingang));
                                                      OrderArrivalDate:= MakeUniDate(DatumStri(PiDat));
                                                      for I := 1 to MaxPruefAuftrag do
                                                        begin
                                                          if Pruefauftrag[I].Art > 0
                                                            then
                                                              begin
                                                                if (((Kundennummer0 = KNr) and (Pruefauftrag[I].FuerKunde = 0)) or
                                                                    ((Kundennummer1 = KNr) and (Pruefauftrag[I].FuerKunde = 1)) or
                                                                    ((Kundennummer2 = KNr) and (Pruefauftrag[I].FuerKunde = 2)))
                                                                then
                                                                  begin
                                                                    GetARPruefung(PIDat,PiLfd,I,PBSatz);
                                                                    if Pruefauftrag[I].Status = 2
                                                                      then
                                                                        begin
                                                                          SampleReportNo:=cxPB + GetPiKey(PBSatz.PbDat,PBSatz.PBLfd);
                                                                          case PBSatz.PbKorrNr of
                                                                            0: SampleReportNo:= SampleReportNo + '';
                                                                          else SampleReportNo:= SampleReportNo + Chr(64+PBSatz.PbKorrNr);
                                                                          end;
                                                                        end
                                                                      else
                                                                        begin
                                                                          SampleReportNo:='';
                                                                        end;
                                                                    CL(true,SampleID,fs1);
                                                                    CL(true,SampleDescription,fs1);
                                                                    CL(true,SampleArrivalDate,fs1);
                                                                    CL(true,Stri(PruefAuftrag[I].PaNr),Fs1);
                                                                    CL(true,OrderArrivalDate,fs1);
                                                                    CL(true,Strip(PBSatz.KundenAuftrag),fs1);
                                                                    //AnalyseSatz laden
                                                                    GetAnalyseArt(Pruefauftrag[I].Art,AnalyseSatz);
                                                                    if KuSatz.Sprache = 1
                                                                      then
                                                                        begin
                                                                          CL(true,strip(AnalyseSatz.LangTextE),fs1);
                                                                          case PruefAuftrag[I].Status of
                                                                           0: begin
                                                                                CL(true,'Sample arrived',fs1);
                                                                                CL(true,SampleReportNo,fs1);
                                                                                CL(false,'result pending',fs1);
                                                                              end;
                                                                           1: begin
                                                                                CL(true,'test result determinated',fs1);
                                                                                CL(true,SampleReportNo,fs1);
                                                                                CL(false,'result pending',fs1);
                                                                              end;
                                                                           2: begin
                                                                                CL(true,'sample report sent',fs1);
                                                                                CL(true,SampleReportNo,fs1);
                                                                                case Pruefauftrag[I].PruefErgebnis of
                                                                                  0: CL(false,'no result',fs1);
                                                                                  1,2: CL(false,'Test Ok',fs1);
                                                                                  3: CL(false,'Test failed',fs1);
                                                                                end;
                                                                              end;
                                                                          end;
                                                                        end
                                                                      else
                                                                        begin
                                                                          CL(true,Strip(AnalyseSatz.LangTextD),fs1);
                                                                          case PruefAuftrag[I].Status of
                                                                           0: begin
                                                                                CL(true,'Probe erhalten',fs1);
                                                                                CL(true,SampleReportNo,fs1);
                                                                                CL(false,'Ergebnis steht noch aus',fs1);
                                                                              end;
                                                                           1: begin
                                                                                CL(false,'Ergebnisdaten erfasst',fs1);
                                                                                CL(true,SampleReportNo,fs1);
                                                                                CL(false,'Ergebnis steht noch aus',fs1);
                                                                              end;
                                                                           2: begin
                                                                                CL(true,'Prüfbericht gesendet',fs1);
                                                                                CL(true,SampleReportNo,fs1);
                                                                                case Pruefauftrag[I].PruefErgebnis of
                                                                                  0: CL(false,'kein Ergebnis',fs1);
                                                                                  1,2: CL(false,'Test i.O.',fs1);
                                                                                  3: CL(false,'Test nicht i.O.',fs1);
                                                                                end;
                                                                              end;
                                                                          end;
                                                                        end;
                                                                    end;
                                                              end;
                                                        end;
                                                    end
                                                else
                                                  begin
                                                    SampleID:= GetPiKey(PIDat,PILfd);
                                                    SampleDescription:= Strip(Charge1) + ' ' + strip(Charge2);
                                                    SampleArrivalDate:= MakeUniDate(DatumStri(ProbenEingang));
                                                    for I := 1 to MaxPruefAuftrag do
                                                      begin
                                                        if Pruefauftrag[I].Art > 0
                                                          then
                                                            begin
                                                              if (((Kundennummer0 = KNr) and (Pruefauftrag[I].FuerKunde = 0)) or
                                                                  ((Kundennummer1 = KNr) and (Pruefauftrag[I].FuerKunde = 1)) or
                                                                  ((Kundennummer2 = KNr) and (Pruefauftrag[I].FuerKunde = 2)))
                                                              then
                                                                begin
                                                                  if (Pruefauftrag[I].NachuntersuchNr > 0) and (NachuntersuchTab[Pruefauftrag[I].NachuntersuchNr].NachAm >= Startdatum)
                                                                    then
                                                                      begin
                                                                        OrderArrivalDate:= MakeUniDate(DatumStri(NachuntersuchTab[Pruefauftrag[I].NachuntersuchNr].NachAm));
                                                                        GetARPruefung(PIDat,PiLfd,I,PBSatz);
                                                                        if Pruefauftrag[I].Status = 2
                                                                          then
                                                                            begin
                                                                              SampleReportNo:=cxPB + GetPiKey(PBSatz.PbDat,PBSatz.PBLfd);
                                                                              case PBSatz.PbKorrNr of
                                                                                0: SampleReportNo:= SampleReportNo + '';
                                                                              else SampleReportNo:= SampleReportNo + Chr(64+PBSatz.PbKorrNr);
                                                                              end;
                                                                            end
                                                                          else
                                                                            begin
                                                                              SampleReportNo:='';
                                                                            end;
                                                                        CL(true,SampleID,fs1);
                                                                        CL(true,SampleDescription,fs1);
                                                                        CL(true,SampleArrivalDate,fs1);
                                                                        CL(true,Stri(PruefAuftrag[I].PaNr),Fs1);
                                                                        CL(true,OrderArrivalDate,fs1);
                                                                        CL(true,Strip(PBSatz.KundenAuftrag),fs1);
                                                                        //AnalyseSatz laden
                                                                        GetAnalyseArt(Pruefauftrag[I].Art,AnalyseSatz);
                                                                        if KuSatz.Sprache = 1
                                                                          then
                                                                            begin
                                                                              CL(true,strip(AnalyseSatz.LangTextE),fs1);
                                                                              case PruefAuftrag[I].Status of
                                                                               0: begin
                                                                                    CL(true,'Sample arrived',fs1);
                                                                                    CL(true,SampleReportNo,fs1);
                                                                                    CL(false,'result pending',fs1);
                                                                                  end;
                                                                               1: begin
                                                                                    CL(true,'test result determinated',fs1);
                                                                                    CL(true,SampleReportNo,fs1);
                                                                                    CL(false,'result pending',fs1);
                                                                                  end;
                                                                               2: begin
                                                                                    CL(true,'sample report sent',fs1);
                                                                                    CL(true,SampleReportNo,fs1);
                                                                                    case Pruefauftrag[I].PruefErgebnis of
                                                                                      0: CL(false,'no result',fs1);
                                                                                      1,2: CL(false,'Test Ok',fs1);
                                                                                      3: CL(false,'Test failed',fs1);
                                                                                    end;
                                                                                  end;
                                                                              end;
                                                                            end
                                                                          else
                                                                            begin
                                                                              CL(true,Strip(AnalyseSatz.LangTextD),fs1);
                                                                              case PruefAuftrag[I].Status of
                                                                               0: begin
                                                                                    CL(true,'Probe erhalten',fs1);
                                                                                    CL(true,SampleReportNo,fs1);
                                                                                    CL(false,'Ergebnis erwartet',fs1);
                                                                                  end;
                                                                               1: begin
                                                                                    CL(false,'Ergebnisdaten erfasst',fs1);
                                                                                    CL(true,SampleReportNo,fs1);
                                                                                    CL(false,'Ergebnis erwartet',fs1);
                                                                                  end;
                                                                               2: begin
                                                                                    CL(true,'Prüfbericht gesendet',fs1);
                                                                                    CL(true,SampleReportNo,fs1);
                                                                                    case Pruefauftrag[I].PruefErgebnis of
                                                                                      0: CL(false,'kein Ergebnis',fs1);
                                                                                      1,2: CL(false,'Test i.O.',fs1);
                                                                                      3: CL(false,'Test nicht i.O.',fs1);
                                                                                    end;
                                                                                  end;
                                                                              end;
                                                                            end;
                                                                      end;
                                                                 end;
                                                            end;
                                                        end;
                                                  end;
                                              end;
                                          end;
                                      ArProbPiVz.NextStr(st,PsNr,Found);
                                    end;
                                end;
                            end;
                          //aktuelles Archiv
                          ProbPiVz.FirstStr(st,Psnr,found);
                          while found do
                          begin
                            LoadProbe(Psnr,PiSatz);
                            With PiSatz do
                              begin
                                if((Kundennummer0 = Knr) or (Kundennummer1 = Knr) or (Kundennummer2 = Knr))
                                  then
                                    begin
                                      if PiDat >= StartDatum
                                        then
                                          begin
                                            SampleID:= GetPiKey(PIDat,PILfd);
                                            SampleDescription:= Strip(Charge1) + ' ' + strip(Charge2);
                                            SampleArrivalDate:= MakeUniDate(DatumStri(ProbenEingang));
                                            OrderArrivalDate:= MakeUniDate(DatumStri(PiDat));
                                            for I := 1 to MaxPruefAuftrag do
                                              begin
                                                if Pruefauftrag[I].Art > 0
                                                  then
                                                    begin
                                                      if (((Kundennummer0 = KNr) and (Pruefauftrag[I].FuerKunde = 0)) or
                                                          ((Kundennummer1 = KNr) and (Pruefauftrag[I].FuerKunde = 1)) or
                                                          ((Kundennummer2 = KNr) and (Pruefauftrag[I].FuerKunde = 2)))
                                                      then
                                                        begin
                                                          GetPruefung(PIDat,PiLfd,I,PBSatz);
                                                          if Pruefauftrag[I].Status = 2
                                                            then
                                                              begin
                                                                SampleReportNo:=cxPB + GetPiKey(PBSatz.PbDat,PBSatz.PBLfd);
                                                                case PBSatz.PbKorrNr of
                                                                  0: SampleReportNo:= SampleReportNo + '';
                                                                  else SampleReportNo:= SampleReportNo + Chr(64+PBSatz.PbKorrNr);
                                                                end;
                                                              end
                                                            else
                                                              begin
                                                                SampleReportNo:='';
                                                              end;
                                                          CL(true,SampleID,fs1);
                                                          CL(true,SampleDescription,fs1);
                                                          CL(true,SampleArrivalDate,fs1);
                                                          CL(true,Stri(PruefAuftrag[I].PaNr),Fs1);
                                                          CL(true,OrderArrivalDate,fs1);
                                                          CL(true,Strip(PBSatz.KundenAuftrag),fs1);
                                                          //AnalyseSatz laden
                                                          GetAnalyseArt(Pruefauftrag[I].Art,AnalyseSatz);
                                                          if KuSatz.Sprache = 1
                                                            then
                                                              begin
                                                                CL(true,strip(AnalyseSatz.LangTextE),fs1);
                                                                case PruefAuftrag[I].Status of
                                                                 0: begin
                                                                      CL(true,'Sample arrived',fs1);
                                                                      CL(true,SampleReportNo,fs1);
                                                                      CL(false,'result pending',fs1);
                                                                    end;
                                                                 1: begin
                                                                      CL(true,'test result determinated',fs1);
                                                                      CL(true,SampleReportNo,fs1);
                                                                      CL(false,'result pending',fs1);
                                                                    end;
                                                                 2: begin
                                                                      CL(true,'sample report sent',fs1);
                                                                      CL(true,SampleReportNo,fs1);
                                                                      case Pruefauftrag[I].PruefErgebnis of
                                                                        0: CL(false,'no result',fs1);
                                                                        1,2: CL(false,'Test Ok',fs1);
                                                                        3: CL(false,'Test failed',fs1);
                                                                      end;
                                                                    end;
                                                                end;
                                                              end
                                                            else
                                                              begin
                                                                CL(true,Strip(AnalyseSatz.LangTextD),fs1);
                                                                case PruefAuftrag[I].Status of
                                                                 0: begin
                                                                      CL(true,'Probe erhalten',fs1);
                                                                      CL(true,SampleReportNo,fs1);
                                                                      CL(false,'Ergebnis erwartet',fs1);
                                                                    end;
                                                                 1: begin
                                                                      CL(false,'Ergebnisdaten erfasst',fs1);
                                                                      CL(true,SampleReportNo,fs1);
                                                                      CL(false,'Ergebnis erwartet',fs1);
                                                                    end;
                                                                 2: begin
                                                                      CL(true,'Prüfbericht gesendet',fs1);
                                                                      CL(true,SampleReportNo,fs1);
                                                                      case Pruefauftrag[I].PruefErgebnis of
                                                                        0: CL(false,'kein Ergebnis',fs1);
                                                                        1,2: CL(false,'Test i.O.',fs1);
                                                                        3: CL(false,'Test nicht i.O.',fs1);
                                                                      end;
                                                                    end;
                                                                end;
                                                              end;
                                                          end;
                                                    end;
                                              end;
                                          end
                                      else
                                        begin
                                          SampleID:= GetPiKey(PIDat,PILfd);
                                          SampleDescription:= Strip(Charge1) + ' ' + strip(Charge2);
                                          SampleArrivalDate:= MakeUniDate(DatumStri(ProbenEingang));
                                          for I := 1 to MaxPruefAuftrag do
                                            begin
                                              if Pruefauftrag[I].Art > 0
                                                then
                                                  begin
                                                    if (((Kundennummer0 = KNr) and (Pruefauftrag[I].FuerKunde = 0)) or
                                                        ((Kundennummer1 = KNr) and (Pruefauftrag[I].FuerKunde = 1)) or
                                                        ((Kundennummer2 = KNr) and (Pruefauftrag[I].FuerKunde = 2)))
                                                    then
                                                      begin
                                                        if (Pruefauftrag[I].NachuntersuchNr > 0) and (NachuntersuchTab[Pruefauftrag[I].NachuntersuchNr].NachAm >= StartDatum)
                                                          then
                                                            begin
                                                              OrderArrivalDate:= MakeUniDate(DatumStri(NachuntersuchTab[Pruefauftrag[I].NachuntersuchNr].NachAm));
                                                              GetPruefung(PIDat,PiLfd,I,PBSatz);
                                                              if Pruefauftrag[I].Status = 2
                                                                then
                                                                  begin
                                                                    SampleReportNo:=cxPB + GetPiKey(PBSatz.PbDat,PBSatz.PBLfd);
                                                                    case PBSatz.PbKorrNr of
                                                                      0: SampleReportNo:= SampleReportNo + '';
                                                                    else SampleReportNo:= SampleReportNo + Chr(64+PBSatz.PbKorrNr);
                                                                    end;
                                                                  end
                                                                else
                                                                  begin
                                                                    SampleReportNo:='';
                                                                  end;
                                                              CL(true,SampleID,fs1);
                                                              CL(true,SampleDescription,fs1);
                                                              CL(true,SampleArrivalDate,fs1);
                                                              CL(true,Stri(PruefAuftrag[I].PaNr),Fs1);
                                                              CL(true,OrderArrivalDate,fs1);
                                                              CL(true,Strip(PBSatz.KundenAuftrag),fs1);
                                                              //AnalyseSatz laden
                                                              GetAnalyseArt(Pruefauftrag[I].Art,AnalyseSatz);
                                                              if KuSatz.Sprache = 1
                                                                then
                                                                  begin
                                                                    CL(true,strip(AnalyseSatz.LangTextE),fs1);
                                                                    case PruefAuftrag[I].Status of
                                                                     0: begin
                                                                          CL(true,'Sample arrived',fs1);
                                                                          CL(true,SampleReportNo,fs1);
                                                                          CL(false,'result pending',fs1);
                                                                        end;
                                                                     1: begin
                                                                          CL(true,'test result determinated',fs1);
                                                                          CL(true,SampleReportNo,fs1);
                                                                          CL(false,'result pending',fs1);
                                                                        end;
                                                                     2: begin
                                                                          CL(true,'sample report sent',fs1);
                                                                          CL(true,SampleReportNo,fs1);
                                                                          case Pruefauftrag[I].PruefErgebnis of
                                                                            0: CL(false,'no result',fs1);
                                                                            1,2: CL(false,'Test Ok',fs1);
                                                                            3: CL(false,'Test failed',fs1);
                                                                          end;
                                                                        end;
                                                                    end;
                                                                  end
                                                                else
                                                                  begin
                                                                    CL(true,Strip(AnalyseSatz.LangTextD),fs1);
                                                                    case PruefAuftrag[I].Status of
                                                                     0: begin
                                                                          CL(true,'Probe erhalten',fs1);
                                                                          CL(true,SampleReportNo,fs1);
                                                                          CL(false,'Ergebnis erwartet',fs1);
                                                                        end;
                                                                     1: begin
                                                                          CL(false,'Ergebnisdaten erfasst',fs1);
                                                                          CL(true,SampleReportNo,fs1);
                                                                          CL(false,'Ergebnis erwartet',fs1);
                                                                        end;
                                                                     2: begin
                                                                          CL(true,'Prüfbericht gesendet',fs1);
                                                                          CL(true,SampleReportNo,fs1);
                                                                          case Pruefauftrag[I].PruefErgebnis of
                                                                            0: CL(false,'kein Ergebnis',fs1);
                                                                            1,2: CL(false,'Test i.O.',fs1);
                                                                            3: CL(false,'Test nicht i.O.',fs1);
                                                                          end;
                                                                        end;
                                                                    end;
                                                                  end;
                                                            end;
                                                      end;
                                                  end;
                                              end;
                                        end;
                                    end;
                                  ProbPiVz.NextStr(st,PsNr,Found);
                              end;
                          end;

                        fs1.free;
                        Trace('FTP Done...(fs1.free)');
                        try                                                     //XF 15.07.2015 Beginn
                          //Datei auf den FTP- Server hochladen
                          IdFTP1.TransferType := ftASCII;
                          Trace('FTP Done...(IdFTP1.TransferType)');
                          //
                          IdFtp1.ChangeDir('/');                                  //Ins ROOT- Verzeichnis wechseln
                          Trace('FTP Done...(IdFtp1.ChangeDir /)');
                          //
                          IdFtp1.ChangeDir(Strip(KuSatz.FTPVerz));                //Von dort aus ins 'Kundenverzeichnis' wechseln
                          Trace('FTP Done...(IdFtp1.ChangeDir ('+Strip(KuSatz.FTPVerz)+'))');
                          //
                          //Replace(sh,',',';',[rfReplaceAll])
                          Trace('FTP To do...(IdFtp1.Put ('+LocalPath + ' , ' + ExtractFileName(LocalPath)+'))');
                          IdFTP1.Put(LocalPath, ExtractFileName(LocalPath));      //Datei hochladen
                          Trace('FTP Done...(IdFTP1.Put)');
                        except
                          // etwas ist passiert...
                          Trace('FTP Done...(Inside TRY)');
                        end;                                                    //XF 15.07.2015 Ende

                        Trace('Kunde '+Stri(KNr)+' '+Strip(KuSatz.KKuerzel)+' hochgeladen');

                      end;
                end;
          KundenNrVz.NextInt(KNr,sn,found);
          //Trace('FTP Done...(Next Kunden)');
        end;
  IdFtp1.Disconnect;
  Trace('FTP Done...(IdFtp1.Disconnect)');
  idFtp1.Free;
  Trace('FTP beendet');
end; {FTP_Hochlanden}

//
Procedure TMain.TagPIs_NachDB;
var
    PiSatz   : ProbenType;
    PSatz   : PruefType;
    jahr, mon, tag : word;
    jahrInt, monInt, tagInt,
    i, sn, snPrf : integer;
    ldfPIs, sentPIs: integer;
    mPI_Key,heuteStrDat, currStrDat: string;
    found   : boolean;
    s,st : AnsiString;
    mDatumPara : TStringList;
    mUniLabSql: TdUniLabSql;
begin
	//
  mDatumPara := TStringList.Create;
  try
    mDatumPara.Text := Trim(ParamStr(4));
    // Beispiel-Format: /Datum=20230608 -> 08.06.2023
    s := Trim(mDatumPara.Values['/Datum']);
    if (s <> '')
    then begin
      s := mDatumPara.Values['/Datum'];
      TryStrToInt(Copy(s,1,4),jahrInt);
      TryStrToInt(Copy(s,5,2),monInt);
      TryStrToInt(Copy(s,7,2),tagInt);
      jahr := JahrInt;
      mon := monInt;
      tag := tagInt;
    end
    else DecodeDate(Date,jahr,mon,tag);
  finally
    mDatumPara.Free;
  end;
//  DecodeDate(Date,jahr,mon,tag);
  heuteStrDat :=  Rights('0'+stri(tag),2)+'.'+
                  Rights('0'+stri(mon),2)+'.'+
                  Rights('000'+stri(jahr),4);
  ldfPIs := 0;
  sentPIs := 0;
  //
	//nun die Aktuellen Daten exportiern
  OpenArchiv(0);
	ProbPiVz.FirstStr(st,sn,found);
  mUniLabSql:= TdUniLabSql.Create(nil);
  try
    while found do
    begin
      LoadProbe(sn,PiSatz);
      With PiSatz do
      begin
        if PiDat > 0 then
        begin
          ldfPIs := ldfPIs + 1;
          currStrDat := DatumStri(PiDat);
          if (currStrDat = heuteStrDat) then
          begin
            mPI_Key := GetPiKey(PiSatz.PiDat,PiSatz.PiLfd);
            { TODO : TdUniLabSql.Static_SendProbe2DB(PiSatz) -> Nicht Static implementieren }
            mUniLabSql.SendProbe2DB(PiSatz);
            trace(Format('LaDIS SENDTAGPINACHDB - Laufende PI: %s - mUniLabSql.SendProbe2DB -> OK',[mPI_Key]));
            sentPIs := sentPIs + 1;
            //
            for i := 1 to MaxPruefauftrag do
            begin
              if (Pruefauftrag[i].Art > 0)
              then begin
                snPrf := PruefVZ.ReadStr(GetPruefKey(PiDat, PILfd, i));
                if (snPrf > 0) then
                begin
                  GetPruefung(PIDat, PILfd, i, PSatz);
                  { TODO : { TODO : TdUniLabSql.Static_SendPruef2DB(PiSatz) -> Nicht Static implementieren }
                  mUniLabSql.SendPruef2DB(PSatz);
                  trace(Format('LaDIS SENDTAGPINACHDB - Laufende PI: %s - uLfd: %d - mUniLabSql.SendPruef2DB -> OK',[mPI_Key,i]));
                end;
              end;
            end; // ---> FOR i...
            //
          end;
        end;
      end;
      //
      ProbPiVz.NextStr(st,sn,found);
    END;//while
  finally
    mUniLabSql.Free;
  end;
  //
  trace('LaDIS SENDTAGPINACHDB - Laufende PI:' + stri(ldfPIs) + ' - Sent to DB:' + stri(sentPIs));
end;

Procedure TMain.XML_Herstellen;
var KuSatz  : KundenType;
    Data    : ProbenType;
    PSatz   : PruefType;
    AnSatz  : AnalyseType;
    pbst    : string;
    Drucker : TDru;
    iPB,zPB : integer;
    mSeite  : integer;
    kundNr  : integer;
    ForceKnd: string;
    Stl     : TStringList;
    //
    procedure StartPbeingabe(st, kd:string);
    var i,sn : integer;
        mj : TMonatJahr;
        pbStr, piStr : string;
        ForceIKd: integer;
        mSprachen: TStringList;
    begin
      mSprachen:= TStringList.Create;
      try
        mj:=0;
        sn:=ProbPbVz.ReadStr(st);  // 10-stell. PB-Schlüssel
        if sn>0 then
        begin
          LoadProbe(sn,Data);
        end
        else
        begin
          mj:=GetMJ(Vali(Copy(st,3,2)),2000+Vali(Copy(st,1,2)));
          for i:=0 to 11 do      // max 1 Jahr rückwärts durchsuchen
          begin
            if ArchivExists(mj-i) then
            begin
              OpenArchiv(mj-i);
              sn:=ArProbPbVz.ReadStr(st);
              if sn>0 then
              begin
                LoadArProbe(sn,Data);
                break;
              end;
            end;
          end;
        end;
        //
        if (sn>0) then
        begin
          mSeite := 0;
          piStr := GetPiKey(Data.PiDat,Data.PiLfd);
          for i:=1 to MaxPruefAuftrag do
          begin
            pbStr := GetPiKey(Data.PruefAuftrag[i].PBDat,Data.PruefAuftrag[i].PBLfd);
            if (pbStr = st) then
            begin
              pbStr := 'Gefunden!!!';
              trace('LaDIS Start - XML_PBEXPORT - Gefunden!'+st+' - KD '+kd);
              GetAnalyseart(Data.PruefAuftrag[i].Art,AnSatz);
              //
              sn:=0;
              Clear(PSatz,Sizeof(PSatz));
              if Data.Abgeschlossen=0 then // immer noch geöffnet ==> raus
              begin
                if XML_PBEXPALL then
                begin
                  sn:=PruefVz.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,i));
                  if sn>0 then
                  begin
                    fSeek(fPruef,sn);
                    fRead(fPruef,PSatz);
                  end;
                end
                else
                begin
                  sn:=0;
                end;
              end
              else
              begin
                //OpenArchiv(mj);
                sn:=ArPruefVz.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,i));
                if sn>0 then
                begin
                  fSeek(fArPruef,sn);
                  fRead(fArPruef,PSatz);
                end;
              end;
              if sn>0 then
              begin
                if (Data.PruefAuftrag[i].FuerKunde=1)
                  then kundNr:=Data.KundenNummer1
                  else if (Data.PruefAuftrag[i].FuerKunde=2)
                    then kundNr:=Data.KundenNummer2
                    else kundNr:=Data.KundenNummer0;
                //DruckePruefBericht3(false,false,Data.KundenNummer0,Data,PSatz,AnSatz,Drucker,true,true);
                ForceIKd := 0;
                if (length(kd)<>0) then
                begin
                  try
                    trace('LaDIS XML_PBEXPORT - TRY Force kunde ' + kd);
                    ForceIKd := Vali(kd);
                  except
                    ForceIKd := 0;
                  end;
                end;
                TProbeEin.HoleSprachen(mSprachen,Data.PBSpracheEx);
                DruckePruefBericht4(false, false, kundNr, Data, PSatz, AnSatz, Drucker, true, true, ForceIKd,false,mSprachen, mSeite);
                trace('LaDIS XML_PBEXPORT - Original Kunde '+ stri(kundNr)+' - Forced Kunde ' + stri(ForceIKd) + '!');
                //
                break;
              end;
            end;
            //
          end;
        end;
      finally
        mSprachen.Free;
      end;
    end;
    //
begin
  Drucker:=nil;
  //
  if FileExists(NormDirVz+'XMLS\PB2XML.TXT')=false then exit;
  //
  Stl:=TStringlist.Create;
  Stl.Loadfromfile(NormDirVz+'XMLS\PB2XML.TXT');
  zPB:=0;
  for iPB:=0 to Stl.Count-1 do
  begin
    pbst := trim(Stl[iPB]);
    if ((length(pbst)=12) or ((length(pbst)=20)))then
    begin
      if (copy(pbst,1,2)='PB') then
      begin
        // Force der KUNDE-Nr
        ForceKnd := '';
        if (length(pbst)=20) then
        begin
          if (copy(pbst,13,3)='|KN') then
          begin
            ForceKnd := Copy(pbst,16,5);
          end;
        end;
        //pbst:='PB1502030005';
        pbst:=Copy(pbst,3,10);
        //
        try
          StartPbeingabe(pbst, ForceKnd);
        except
          trace('LaDIS Start - XML_PBEXPORT - Exception with ' + pbst + '!');
        end;
      end;
    end;
  end;
  Stl.Free;
  //
  trace('LaDIS Start - XML_PBEXPORT - Vorende!');
end;

procedure TMain.Zeitraum1Click(Sender: TObject);
var
  mVonDatum : TDateTime;
  mMonateStr : String;
  mAnzahlMonate : integer;
  mJahr, mMonat, mTag : word;
begin
  if not CheckZugriff(271) then
  begin
    LadisMessage(cKeineBerechtigung + ' (271)!');
    exit;
  end;

  if not CheckUniqueUser
  then exit;

  repeat
    if not InputQuery('Wieviel Monate zurück?', 'Monate', mMonateStr)
    then exit;

    mAnzahlMonate := ValI(mMonateStr);

    if ((mAnzahlMonate > 12)or(mAnzahlMonate < 0))
    then begin
      LadisMessage('Anzahl der Monate muss zwischen 0 und 12 sein!');
      continue;
    end;

    if not StrIsDigit(mMonateStr)
    then begin
      LadisMessage('Eingabe ist keine Zahl!');
      continue;
    end;

    break;
  until false;

  mVondatum := IncMonth(now,-mAnzahlMonate);
  DecodeDate(mVonDatum, mJahr, mMonat, mTag);
  mVonDatum := EncodeDate(mJahr, mMonat, 1);
  TPrognose.StaticDoPrognoseZeitraum(mVondatum,
                                     true // true ->  // Mit Prognose-Protokoll
                                     );
end;

//
// XF 12.05.2017 Beginn
// PDF2PRINT.TXT
Procedure TMain.PDF_Batch_Herstellen;
var Data    : ProbenType;
    PSatz   : PruefType;
    AnSatz  : AnalyseType;
    pbst    : string;
    Drucker : TDru;
    iPB,zPB : integer;
    Stl     : TStringList;
    //
    mSeite,
    wobinich : integer;
    //
    procedure StartPDFEingabe(st:string);
    var i,sn : integer;
        mj : TMonatJahr;
        pbStr, piStr : string;
        ForceIKd: integer;
        mSprachen: TStringList;
    begin
      mSprachen := TStringList.Create;
      try
        wobinich := 10;
        mj:=0;
        sn:=ProbPbVz.ReadStr(st);  // 10-stell. PB-Schlüssel
        if sn>0 then
        begin
          LoadProbe(sn,Data);
        end
        else
        begin
          mj:=GetMJ(Vali(Copy(st,3,2)),2000+Vali(Copy(st,1,2)));
          for i:=0 to 11 do      // max 1 Jahr rückwärts durchsuchen
          begin
            if ArchivExists(mj-i) then
            begin
              OpenArchiv(mj-i);
              sn:=ArProbPbVz.ReadStr(st);
              if sn>0 then
              begin
                LoadArProbe(sn,Data);
                break;
              end;
            end;
          end;
        end;
        //
        if (sn>0) then
        begin
          mSeite := 0;
          piStr := GetPiKey(Data.PiDat,Data.PiLfd);
          for i:=1 to MaxPruefAuftrag do
          begin
            pbStr := GetPiKey(Data.PruefAuftrag[i].PBDat,Data.PruefAuftrag[i].PBLfd);
            if (pbStr = st) then
            begin
              pbStr := 'Gefunden!!!';
              trace('LaDIS Start - PDF_Batch_Herstellen - Gefunden!'+st);
              GetAnalyseart(Data.PruefAuftrag[i].Art,AnSatz);
              //
              sn:=0;
              Clear(PSatz,Sizeof(PSatz));
              if Data.Abgeschlossen=0 then // immer noch geöffnet ==> raus
              begin
                sn:=PruefVz.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,i));
                if sn>0 then
                begin
                  fSeek(fPruef,sn);
                  fRead(fPruef,PSatz);
                end;
              end
              else
              begin
                //OpenArchiv(mj);
                sn:=ArPruefVz.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,i));
                if sn>0 then
                begin
                  fSeek(fArPruef,sn);
                  fRead(fArPruef,PSatz);
                end;
              end;
              if sn>0 then
              begin
                wobinich := 20;
                //trace('LaDIS Start - PDF_Batch_Herstellen - Druck');
                //
                Drucker:=TDru.Create();      // PB-PDF
                wobinich := 22;
                //trace('LaDIS Start - PDF_Batch_Herstellen - Druck create');
                Drucker.Reset(4);
                Drucker.Titel:= 'PI' + piStr + '-PB' + st;
                TProbeEin.HoleSprachen(mSprachen,Data.PBSpracheEx);
                DruckePruefBericht4(true, false, 0, Data, PSatz, AnSatz, Drucker, false, true, 0,false,mSprachen,mSeite);
                wobinich := 25;
                //trace('LaDIS Start - PDF_Batch_Herstellen - Druck 10');
                if Drucker.PrintPageNr>0 then
                begin
                  wobinich := 27;
                  //trace('LaDIS Start - PDF_Batch_Herstellen - Druck 20');
                  SetPrinterNr(4);    // nun auf PDF-Drucker einstellen
                  Drucker.Sprachen := mSprachen;
                  Drucker.Print;      // PDF direkt schreiben
                  wobinich := 30;
                  //trace('LaDIS Start - PDF_Batch_Herstellen - Druck 30');
                end
                else Drucker.NoPrint;
                wobinich := 40;
                //trace('LaDIS Start - PDF_Batch_Herstellen - Druck 40');
                Drucker.Free;
                Drucker:=nil;
                wobinich := 50;
                //trace('LaDIS Start - PDF_Batch_Herstellen - Druck 50');
                //
                break;
              end;
            end;
            //
          end;
        end;
      finally
        mSprachen.Free;
      end;
    end;
    //
begin
  Drucker:=nil;
  wobinich := 0;
  //
  if FileExists(NormDirVz+'XMLS\PDF2PRINT.TXT')=false then
  begin
    trace('LaDIS Start - PDF_Batch_Herstellen - Not found:' + NormDirVz+'XMLS\PDF2PRINT.TXT');
    exit;
  end;
  //
  Stl:=TStringlist.Create;
  Stl.Loadfromfile(NormDirVz+'XMLS\PDF2PRINT.TXT');
//##START##
//2WEB-PB1705040358.TXT
//2WEB-PB1705040679.TXT
  zPB:=0;
  for iPB:=0 to Stl.Count-1 do
  begin
    pbst := trim(Stl[iPB]);
    if (Length(pbst)>=21) then
    begin
      if (copy(pbst,6,2)='PB') then
      begin
        pbst:=Copy(pbst,8,10);
        try
          StartPDFEingabe(pbst);
        except
          trace('LaDIS Start - PDF_Batch_Herstellen - Exception with ' + pbst + '! at:' + stri(wobinich));
          try   // Flag the PB to be repeated
              traceout(NormDirVz+'XMLS\PDF2PRINT_ISSUES.TXT', (Stl[iPB] +' ##'+ DateTimeToStr(Now)));
          except
              zPB:=0;
          end;
        end;
      end;
    end;
  end;
  Stl.Free;
  //
  //trace('LaDIS Start - PDF_Batch_Herstellen - Vorende!');
end;
// XF 12.05.2017 Ende
//
Procedure TMain.CheckReorganisierung;
var isAktiv : boolean;
    control : integer;
begin
  //if (PCnr<=1 or PCnr=72) then exit;

  if FileExist(NormDirVz + 'WirReorganisieren.now') then
  begin
    WinClr('------------ Oooooooops !!! -----------------');
    WinSet('-- ');
    WinSet('-- ');
    WinSet('-- Oooooooops !');
    WinSet('-- ');
    WinSet('-- Eine Reorganisierung läuft!!!');
    WinSet('-- ');
    WinSet('-- Bitte verlaßen Sie sofort LaDIS.');
    WinSet('-- ');
    WinSet('-- ');
    WinSet('---------------------------------------------');
    WinShowIcon(0,2,control);
  end;

end;
{s.d.g}

procedure TMain.OnEvalDB_Info(var Msg : TMessage);
var
  mInfo : TStringlist;
begin
  mInfo := TStringlist.Create;
  try
    mInfo.AddStrings(TStringList(Msg.WParam));
    ReplyMessage(0);
//    trace(mInfo.Text);
//    LadisMessage(mInfo.Text);
  finally
    mInfo.Free;
  end;
end;

initialization
  JclStackTrackingOptions := JclStackTrackingOptions + [stExceptFrame];
  JclStartExceptionTracking;
//  ShellExecute(Application.Handle, 'open', 'tregsvr.exe', 'stdole2.tlb', nil, SW_SHOWMINIMIZED);
//  ShellExecute(Application.Handle, 'open', 'tregsvr.exe', 'msvbvm60.dll', nil, SW_SHOWMINIMIZED);
//  ShellExecute(Application.Handle, 'open', 'tregsvr.exe', 'PDFCreator.COM.dll', nil, SW_SHOWMINIMIZED);
//  ShellExecute(Application.Handle, 'open', 'tregsvr.exe', 'C:\Windows\system32\mscomctl.ocx', nil, SW_SHOWMINIMIZED);
  CoInitializeEx(nil,COINIT_MULTITHREADED);
  gProgrammStartZeitpunkt := now;
  Main.StaticGreenFlag := TPngImage.create;
  Main.StaticGreenFlag.LoadFromFile(NormDirVz + 'icons\flag_green.png');
//  TMain.StaticLaborLib :=  LoadPackage('LaborPackage.bpl');
//  if(TMain.StaticLaborLib <= 0)
//  then raise ELadisException.Create('Package "LaborPackage.bpl" konnte nicht geladen werden!');
//  RegisterClass(TLaborManager);
//  gPrintPDF := TPrintPDF.Create;


finalization
  // Uninitialize Exception tracking
//  gPrintPDF.Free;
//  UnregisterClass(TLaborManager);
//  UnloadPackage(TMain.StaticLaborLib);
  Main.StaticGreenFlag.Free;
  JclStopExceptionTracking;
  CoUnInitialize();
end.





