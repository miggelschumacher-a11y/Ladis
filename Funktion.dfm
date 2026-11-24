object Main: TMain
  Left = 1085
  Top = 900
  Hint = '|Das ISEB-Verwaltungsprogramm f'#252'r Labor-Daten '
  HelpContext = 100
  ActiveControl = EndButton
  BorderIcons = [biMinimize]
  BorderStyle = bsSingle
  ClientHeight = 104
  ClientWidth = 534
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clBlack
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  KeyPreview = True
  Menu = Menu
  Position = poDefault
  Scaled = False
  ShowHint = True
  Visible = True
  WindowMenu = Dateimenue
  OnActivate = FormActivate
  OnClose = FormClose
  OnCloseQuery = FormCloseQuery
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnKeyDown = MerkeKeyDown
  OnShow = FormShow
  TextHeight = 13
  object Label1: TLabel
    Left = 4
    Top = 6
    Width = 314
    Height = 24
    Caption = 'LaDIS Lab-Daten-Informations-System'
    Color = clWhite
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clRed
    Font.Height = -19
    Font.Name = 'MS Sans Serif'
    Font.Style = []
    ParentColor = False
    ParentFont = False
  end
  object lblLadisVersionInfo: TLabel
    Left = 3
    Top = 30
    Width = 3
    Height = 13
  end
  object StatusZeile: TStatusBar
    Left = 0
    Top = 47
    Width = 534
    Height = 19
    Panels = <
      item
        Width = 45
      end
      item
        Width = 390
      end
      item
        Width = 80
      end>
    SizeGrip = False
  end
  object EndButton: TBitBtn
    Left = 425
    Top = 4
    Width = 105
    Height = 29
    Hint = 'Beenden des gesamten Programmes'
    Cancel = True
    Caption = 'Beenden'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -11
    Font.Name = 'MS Sans Serif'
    Font.Style = []
    Glyph.Data = {
      66010000424D6601000000000000760000002800000014000000140000000100
      040000000000F000000000000000000000001000000000000000000000000000
      80000080000000808000800000008000800080800000C0C0C000808080000000
      FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00FFCE22FFFFFF
      FFFFECFF0000FFCE2222FFFFFFFFECFF0000FFCE222222FFFFFFECFF0000FFCE
      22222222FFFFECFF0000FFCE222222222FFFECFF0000FFCE222222222FFFECFF
      0000FFCE222222222FFFECFF0000FFCE222222222FFFECFF0000FFCE22222222
      2FFFECFF0000FFCE222222222FFFECFF0000FFCE222222912FFFECFF0000FFCE
      222222991FFFECFF0000FFCE222222262FFFECFF0000FFCE222222222FFFECFF
      0000FFCE222222222FFFECFF0000FFCE222222222FFFECFF0000FFCE22222222
      2FFFECFF0000FFCEEEEEEEEEEEEEECFF0000FFCCCCCCCCCCCCCCCCFF0000FFFF
      FFFFFFFFFFFFFFFF0000}
    ParentFont = False
    TabOrder = 1
    OnClick = PrgBeenden
    OnKeyDown = MerkeKeyDown
  end
  object StatusBar2: TStatusBar
    Left = 0
    Top = 66
    Width = 534
    Height = 19
    Panels = <
      item
        Width = 200
      end
      item
        Width = 50
      end>
  end
  object StatusBar1: TJvStatusBar
    Left = 0
    Top = 85
    Width = 534
    Height = 19
    Panels = <
      item
        Style = psOwnerDraw
        Width = 50
      end>
    SimplePanel = True
  end
  object Menu: TMainMenu
    Left = 88
    Top = 32
    object Dateimenue: TMenuItem
      Caption = '&Datei'
      object UpdateInternet: TMenuItem
        Caption = 'Update aus dem &Internet holen'
        OnClick = UpdateInternetClick
      end
      object UpdateVorbereiten: TMenuItem
        Caption = '&Update-Datei suchen+kopieren'
        OnClick = UpdateVorbereitenClick
      end
      object VerknuepfungErstellen: TMenuItem
        Caption = 'Verkn'#252'pfung zum Starten erstellen'
        OnClick = VerknuepfungErstellenClick
      end
      object N3: TMenuItem
        Caption = '-'
      end
      object FernsteuerungdiesesPCs1: TMenuItem
        Caption = 'Fernsteuerung dieses PCs'
        object FernsteuerungBremen1: TMenuItem
          Caption = 'Fernsteuerungsmodul (Bremen) starten'
          OnClick = FernsteuerungClick
        end
        object FernsteuerungSuhling1: TMenuItem
          Caption = 'Fernsteuerungsmodul (Suhling) starten'
          OnClick = FernsteuerungClick
        end
        object AlternativeFernsteuerung1: TMenuItem
          Caption = 'Alternatives Fernsteuerungsmodul starten'
          OnClick = FernsteuerungClick
        end
      end
      object Datenexport1: TMenuItem
        Caption = 'Datenexport'
        object DatenexportAnalysearten1: TMenuItem
          Caption = 'Datenexport Analysearten'
          OnClick = DatenexportAnalysearten1Click
        end
        object DatenexportKundendaten1: TMenuItem
          Caption = 'Datenexport Kundendaten'
          OnClick = DatenexportKundendaten1Click
        end
        object DatenexportErgebnisse1: TMenuItem
          Caption = 'Datenexport Ergebnisse'
          OnClick = DatenexportErgebnisse1Click
        end
        object DatenexportZusatztexte1: TMenuItem
          Caption = 'Datenexport Zusatz-Ergebnistexte'
          OnClick = DatenexportZusatztexte1Click
        end
        object ImportvonKundendaten1: TMenuItem
          Caption = 'Import von Kundendaten'
          OnClick = ImportvonKundendaten1Click
        end
        object ImportvonLieferdaten1: TMenuItem
          Caption = 'Import von Lieferantendaten'
          OnClick = ImportvonLieferdaten1Click
        end
        object ImportvonAdressdaten1: TMenuItem
          Caption = 'Import von Adressdaten'
          OnClick = ImportvonAdressdaten1Click
        end
        object ImportvonErgebnistexten1: TMenuItem
          Caption = 'Import von Ergebnistexten'
          OnClick = ImportvonErgebnistexten1Click
        end
        object ImportvonzustzlErgebnistexten1: TMenuItem
          Caption = 'Import von zus'#228'tzl.Ergebnistexten'
          OnClick = ImportvonzustzlErgebnistexten1Click
        end
        object ImportvonPaketpreisen1: TMenuItem
          Caption = 'Import von Paketpreisen'
          OnClick = ImportvonPaketpreisen1Click
        end
      end
      object Datensicherung1: TMenuItem
        Caption = 'Datensicherung'
        OnClick = Datensicherung1Click
      end
      object N1: TMenuItem
        Caption = '-'
      end
      object Beenden1: TMenuItem
        Caption = 'B&eenden'
        OnClick = PrgBeenden
      end
    end
    object Verwaltungen: TMenuItem
      Caption = '&Verwaltungen'
      ShortCut = 112
      object VerwKunden: TMenuItem
        Caption = '&Kundenverwaltung'
        OnClick = VerwKundenClick
      end
      object VerwLiefer: TMenuItem
        Caption = '&Lieferantenverwaltung'
        OnClick = VerwLieferClick
      end
      object VerwAdressen: TMenuItem
        Caption = '&weitere Adressen'
        OnClick = VerwAdressenClick
      end
      object Mitarbeiterverwaltung1: TMenuItem
        Caption = 'Mitarbeiterverwaltung'
        OnClick = Mitarbeiterverwaltung1Click
      end
      object DefAnalyseart: TMenuItem
        Caption = 'Definition von &Analysearten'
        OnClick = DefAnalyseartClick
      end
      object DefErgebnistext: TMenuItem
        Caption = 'Definition von &Ergebnistexten'
        OnClick = DefErgebnistextClick
      end
      object DefinitionvonzustzlichenErgebnistexten1: TMenuItem
        Caption = 'Definition von zus'#228'tzlichen Ergebnistexten'
        OnClick = DefinitionvonzustzlichenErgebnistexten1Click
      end
      object DefinitionvonAVersionsTexten1: TMenuItem
        Caption = 'Definition von A-Versions-Texten'
        OnClick = DefinitionvonAVersionsTexten1Click
      end
      object DefinitionvonMethoden1: TMenuItem
        Caption = 'Definition von Methoden'
        OnClick = DefinitionvonMethoden1Click
      end
      object DefinitionvonStrukturen1: TMenuItem
        Caption = 'Definition von Strukturen'
        OnClick = DefinitionvonStrukturen1Click
      end
      object DefinitionvonfestenParameterlisten1: TMenuItem
        Caption = 'Definition von festen Parameterlisten'
        object NeueDefinitionanlegen1: TMenuItem
          Caption = 'Neue Definition anlegen'
          OnClick = NeueDefinitionanlegen1Click
        end
      end
      object DefinitionvonvariablenParameterlisten1: TMenuItem
        Caption = 'Definition von variablen Parameterlisten'
        object NeueDefinitionanlegen2: TMenuItem
          Caption = 'Neue Definition anlegen'
          OnClick = NeueDefinitionanlegen2Click
        end
      end
      object DefinitionvonWertelisten1: TMenuItem
        Caption = 'Definition von Werten in Textform'
        object NeueDefinitionanlegen3: TMenuItem
          Caption = 'Neue Definition anlegen'
          OnClick = NeueDefinitionanlegen3Click
        end
      end
      object DefinitionvonHilfslisten1: TMenuItem
        Caption = 'Definition von Hilfslisten'
        object Lagerraum1: TMenuItem
          Caption = 'Lagerr'#228'ume'
          OnClick = DefinitionZusatztexteClick
        end
        object Vermittler1: TMenuItem
          Caption = 'Vermittler'
          OnClick = DefinitionZusatztexteClick
        end
        object Laborbereiche2: TMenuItem
          Caption = 'Laborbereiche'
          OnClick = DefinitionZusatztexteClick
        end
        object Pruefleiter: TMenuItem
          Caption = 'Pr'#252'fleiter'
          Visible = False
          OnClick = DefinitionZusatztexteClick
        end
        object Herkunftsland: TMenuItem
          Caption = 'Herkunftsl'#228'nder'
          OnClick = DefinitionZusatztexteClick
        end
        object Verpackung1: TMenuItem
          Caption = 'Verpackung'
          OnClick = DefinitionZusatztexteClick
        end
        object Sicherung1: TMenuItem
          Caption = 'Verschlusssicherung'
          OnClick = DefinitionZusatztexteClick
        end
        object Transporteure: TMenuItem
          Caption = 'Transporteure'
          OnClick = DefinitionZusatztexteClick
        end
        object NUangefordertper1: TMenuItem
          Caption = 'NU angefordert per'
          OnClick = DefinitionZusatztexteClick
        end
      end
      object DefinitionvonPaketen1: TMenuItem
        Caption = 'Definition von Paketpreisen f'#252'r Analysen'
        OnClick = DefinitionvonPaketen1Click
      end
      object mnWirkstoffVerwaltung: TMenuItem
        Caption = 'Wirkstoff-Verwaltung'
        OnClick = mnWirkstoffVerwaltungClick
      end
      object HeristoKonfig: TMenuItem
        Caption = 'Heristo-Konfiguration'
        Visible = False
        OnClick = HeristoKonfigClick
      end
      object N2: TMenuItem
        Caption = '-'
      end
      object AnwesenheitPruefleiter1: TMenuItem
        Caption = 'Anwesenheit Pr'#252'fleiter'
        OnClick = AnwesenheitPruefleiter1Click
      end
      object mnParameterKunde: TMenuItem
        Caption = 'Parameter --- Kunde'
        OnClick = mnParameterKundeClick
      end
      object mnPreise: TMenuItem
        Caption = 'Preisverwaltung'
        OnClick = mnPreiseClick
      end
      object mnLafaktu: TMenuItem
        Caption = 'Lafaktu'
        object Wirtschaftsprfer1: TMenuItem
          Caption = 'Wirtschaftspr'#252'fer DB'
          OnClick = Wirtschaftsprfer1Click
        end
        object WirtschaftsprferCSVListe1: TMenuItem
          Caption = 'Wirtschaftspr'#252'fer CSV-Liste'
          OnClick = WirtschaftsprferCSVListe1Click
        end
        object est1: TMenuItem
          Caption = 'Export in DB '
          OnClick = est1Click
        end
        object FaktuDaten1: TMenuItem
          Caption = 'Faktu-Daten'
          OnClick = FaktuDaten1Click
        end
      end
      object WIP1: TMenuItem
        Caption = 'WIP'
        object AbgrenzungoffenePB1: TMenuItem
          Caption = 'WIP-Daten erzeugen'
          OnClick = AbgrenzungoffenePB1Click
        end
        object WIP2: TMenuItem
          Caption = 'CSV gegen DB pr'#252'fen'
          OnClick = WIP2Click
        end
      end
      object mnVorblaetter: TMenuItem
        Caption = 'Vorbl'#228'tter'
        OnClick = mnVorblaetterClick
      end
      object est2: TMenuItem
        Caption = 'Benachrichtigungen'
        OnClick = est2Click
      end
      object mnProbenabschluss: TMenuItem
        Caption = 'Pr'#252'fe Probenabschluss'
        OnClick = mnProbenabschlussClick
      end
      object Prognose2: TMenuItem
        Caption = 'Prognose'
        Visible = False
        object Monate1: TMenuItem
          Caption = 'F'#252'r die letzen Tage (Wie in Ini hinterlegt)'
          OnClick = Monate1Click
        end
      end
      object est3: TMenuItem
        Caption = 'Test'
        OnClick = est1Click
      end
    end
    object Datenerfassung1: TMenuItem
      Caption = 'D&atenerfassung'
      object Probeneingang: TMenuItem
        Caption = 'Probeneingang &erfassen'
        OnClick = ProbeneingangClick
      end
      object APIProbenohneAuftragerfassen1: TMenuItem
        Caption = 'Proben ohne Auftrag (API) erfassen'
        OnClick = APIProbenohneAuftragerfassen1Click
      end
      object AllgemeineInfosmerken1: TMenuItem
        Caption = 'allgemeine Infos merken'
        OnClick = AllgemeineInfosmerken1Click
      end
      object Versanddatumsetzen1: TMenuItem
        Caption = 'Versanddatum &setzen'
        OnClick = VersanddatunSetzen
      end
      object Versandliste1: TMenuItem
        Caption = '&Versandliste drucken'
        OnClick = Versandliste1Click
      end
      object Barcodesnachdrucken1: TMenuItem
        Caption = '&Barcodes nachdrucken'
        OnClick = Barcodesnachdrucken1Click
      end
      object Pruefberichtegenehmingen1: TMenuItem
        Caption = 'Pr'#252'fberichte &genehmingen'
        OnClick = Pruefberichtegenehmingen1Click
      end
      object ProbenBegleitscheininLabor1: TMenuItem
        Caption = 'Proben-Begleitschein in Labor'
        OnClick = ProbenBegleitscheininLabor1Click
      end
      object FoodLimsImport1: TMenuItem
        Caption = 'Proben-Begleitschein fehlt'
        OnClick = FoodLimsImport1Click
      end
      object mnMesswertImportInfo: TMenuItem
        Caption = 'Messwert-Import-Info'
        OnClick = mnMesswertImportInfoClick
      end
      object mnPruefAuftragsliste: TMenuItem
        Caption = 'Pr'#252'fauftrags-Liste'
        OnClick = mnPruefAuftragslisteClick
      end
    end
    object Auswertungen1: TMenuItem
      Caption = 'A&uswertungen'
      object MeldunganVeterinrdienst1: TMenuItem
        Caption = 'Meldung von Nicht-EU-Proben an Veterin'#228'rdienst'
        OnClick = MeldunganVeterinrdienst1Click
      end
      object StatistikderProben1: TMenuItem
        Caption = 'Statistik der Proben abrufen'
        OnClick = StatistikderProben1Click
      end
      object AllePrfberichteeinesKunden1: TMenuItem
        Caption = 'Alle Pr'#252'fberichte eines Kunden'
        OnClick = AllePrfberichteeinesKunden1Click
      end
      object AuswAnalysenListe: TMenuItem
        Caption = 'Liste einer &w'#228'hlbaren Analyse'
        OnClick = AuswAnalysenListeClick
      end
      object AnzahlPBsundPAsermitteln1: TMenuItem
        Caption = 'Anzahl PBs und PIs ermitteln'
        OnClick = AnzahlPBsundPAsermitteln1Click
      end
      object AnalysenauswertungbermehrereJahre1: TMenuItem
        Caption = 'Analysenauswertung '#252'ber mehrere Jahre'
        OnClick = AnalysenauswertungbermehrereJahre2Click
      end
      object WelcherKundehateineAnalysegehabt1: TMenuItem
        Caption = 'Welcher Kunde hat eine Analyse gehabt'
        OnClick = WelcherKundehateineAnalysegehabt1Click
      end
      object ExcelAusgabevonWerteneinerAnalyse1: TMenuItem
        Caption = 'Excel-Ausgabe von Analysewerten'
        OnClick = ExcelAusgabevonWerteneinerAnalyse1Click
      end
      object AllePIseinerAnalysemitrotgelbgrn1: TMenuItem
        Caption = 'Alle PIs einer Analyse mit rot/gelb/gr'#252'n'
        OnClick = AllePIseinerAnalysemitrotgelbgrn1Click
      end
      object ExcelAusgabeListeeinerwhlbarenAnalyse1: TMenuItem
        Caption = 'Excel-Ausgabe Liste einer w'#228'hlbaren Analyse'
        OnClick = ExcelAusgabeListeeinerwhlbarenAnalyse1Click
      end
      object ExcelAusgabeAnzahlproAnalysenartimZeitraum1: TMenuItem
        Caption = 'Excel-Ausgabe Anzahl pro Analysenart im Zeitraum'
        OnClick = AnzahlAktiverAnalysenClick
      end
      object GVOAnalysenimZeitraum1: TMenuItem
        Caption = 'GVO- Analysen im Zeitraum'
        Enabled = False
        Visible = False
        OnClick = GVOAnalysenimZeitraum1Click
      end
      object ExcelAusgabeListeeinerwhlbarenAnalyse2: TMenuItem
        Caption = 'Excel-Ausgabe Liste einer w'#228'hlbaren Analyse(2)'
        Enabled = False
        Visible = False
      end
      object InfosfreinenKundenoffengeradefertig1: TMenuItem
        Caption = 'Infos f'#252'r einen Kunden (offen, gerade fertig)'
        OnClick = InfosfreinenKundenoffengeradefertig1Click
      end
      object E1: TMenuItem
        Caption = 'Excelausgabe von Pr'#252'fberichten nach PA-Nummer'
        OnClick = E1Click
      end
      object ExcelausgabefrSchwermetalle1: TMenuItem
        Caption = 'Excelausgabe f'#252'r Schwermetalle'
        OnClick = ExcelausgabefrSchwermetalle1Click
      end
      object AllePrfberichteeinesKundendetailliert1: TMenuItem
        Caption = 'Alle Pr'#252'fberichte eines Kunden detailliert'
        OnClick = AllePrfberichteeinesKundendetailliert1Click
      end
      object mnLaborliste: TMenuItem
        Caption = 'Laborliste'
        OnClick = mnLaborlisteClick
      end
    end
    object Hilfsprogramme: TMenuItem
      Caption = 'H&ilfsprogramme'
      object HilfSystem: TMenuItem
        Caption = '&System-Stammdaten'
        OnClick = HilfSystemClick
      end
      object HilfDiskverz: TMenuItem
        Caption = 'Disketten-&Verzeichnis'
        OnClick = HilfDiskverzClick
      end
      object HilfReorganisieren: TMenuItem
        Caption = '&Reorganisieren'
        OnClick = HilfReorganisierenClick
      end
      object K1: TMenuItem
        Caption = 'Kundendaten reorganisieren'
        OnClick = K1Click
      end
      object BelegeinsArchivdrucken1: TMenuItem
        Caption = '&Belege ins Archiv drucken'
        Visible = False
        OnClick = BelegeinsArchivdrucken1Click
      end
      object KonsistenzprfungderProbendatei1: TMenuItem
        Caption = 'Konsistenzpr'#252'fung der Probendatei'
        OnClick = KonsistenzprfungderProbendatei1Click
      end
      object ReorganisierenMitCheck: TMenuItem
        Caption = 'Reorganisieren mit Proben-Check (langsam!)'
        OnClick = HilfReorganisierenClick
      end
      object ListederaktivenPCs1: TMenuItem
        Caption = 'Liste der aktiven PCs'
        OnClick = ListederaktivenPCs1Click
      end
      object DoppeltePBNummernsuchen1: TMenuItem
        Caption = 'Doppelte PB-Nummern suchen'
        OnClick = DoppeltePBNummernsuchen1Click
      end
      object HilfInformation: TMenuItem
        Caption = '&Informationen'
        OnClick = HilfInformationClick
      end
      object Programmtest1: TMenuItem
        Caption = '&Programmtest'
        OnClick = Programmtest1Click
      end
      object ProgrammiererHilfsroutinen1: TMenuItem
        Caption = 'Programmierer-Hilfsroutinen'
        object Arbeitsstationstoppen1: TMenuItem
          Caption = 'Arbeitsstation stoppen'
          OnClick = Arbeitsstationstoppen1Click
        end
        object InhaltderProbendatei1: TMenuItem
          Caption = 'Inhalt der Probendatei'
          OnClick = InhaltderProbendatei1Click
        end
        object InhaltSchlsselverzeichnis1: TMenuItem
          Caption = 'Inhalt Schl'#252'sselverzeichnis'
          OnClick = InhaltSchlsselverzeichnis1Click
        end
        object SuchTest1: TMenuItem
          Caption = 'Such-Test'
          OnClick = SuchTest1Click
        end
        object PIInfosauslesen1: TMenuItem
          Caption = 'PI- Infos auslesen'
          OnClick = PIInfosauslesen1Click
        end
        object PINRFileExport1: TMenuItem
          Caption = 'PI-Nr S'#228'tze exportieren'
          OnClick = PINRFileExport1Click
        end
        object Einzeldatensatzauslesen1: TMenuItem
          Caption = 'Einzeldatensatz auslesen'
          OnClick = Einzeldatensatzauslesen1Click
        end
        object Einzeldatensatzeinfgen1: TMenuItem
          Caption = 'Einzeldatensatz einf'#252'gen'
          OnClick = Einzeldatensatzeinfgen1Click
        end
        object EinenodermehrereDatenstzeauslesen1: TMenuItem
          Caption = 'Einen oder mehrere Datens'#228'tze auslesen'
          OnClick = EinenodermehrereDatenstzeauslesen1Click
        end
        object EinenodermehrereDatenstzeeinlesen1: TMenuItem
          Caption = 'Einen oder mehrere Datens'#228'tze einf'#252'gen'
          OnClick = EinenodermehrereDatenstzeeinlesen1Click
        end
        object PANummernnachtragen1: TMenuItem
          Caption = 'PA-Nummer nachtragen'
          OnClick = PANummernnachtragen1Click
        end
        object MehrerePANummerndern1: TMenuItem
          Caption = 'Mehrere PA Nummer '#228'ndern'
          OnClick = MehrerePANummerndern1Click
        end
        object PBNummernachtragen1: TMenuItem
          Caption = 'PB- Nummer nachtragen'
          OnClick = PBNummernachtragen1Click
        end
        object EineodermehrerePBNummernnachtragen1: TMenuItem
          Caption = 'Eine oder mehrere PB-Nummern nachtragen'
          OnClick = EineodermehrerePBNummernnachtragen1Click
        end
        object N4: TMenuItem
          Caption = '-'
        end
        object PBNummeraustauschen1: TMenuItem
          Caption = 'PB- Nummer austauschen'
          OnClick = PBNummeraustauschen1Click
        end
        object PISatzauslesenmitanderePINr1: TMenuItem
          Caption = 'PI-Satz auslesen (mit andere PI-Nr)'
          OnClick = PISatzauslesenmitanderePINr1Click
        end
        object N5: TMenuItem
          Caption = '-'
        end
        object LscheneinesDatensatzesausderPrfdateiVorsicht2: TMenuItem
          Caption = 'L'#246'schen eines Datensatzes aus der PROBENdatei (Vorsicht !)'
          OnClick = LscheneinesDatensatzesausderPrfdateiVorsicht2Click
        end
        object LscheneinesDatensatzesausderPrfdateiVorsicht1: TMenuItem
          Caption = 'L'#246'schen eines Datensatzes aus der Pr'#252'fdatei (Vorsicht !)'
          OnClick = LscheneinesDatensatzesausderPrfdateiVorsicht1Click
        end
        object MehrereDatenstzeausPruef1: TMenuItem
          Caption = 'Mehrere Datens'#228'tze aus Pruefdatei l'#246'schen'
          OnClick = MehrereDatenstzeausPruef1Click
        end
        object N6: TMenuItem
          Caption = '-'
        end
        object AnalysecodeausderPrfdateistimmen1: TMenuItem
          Caption = 'Analysecode aus der Pr'#252'fdatei stimmen'
          OnClick = AnalysecodeausderPrfdateistimmen1Click
        end
        object FaktuDatenBerichtigen: TMenuItem
          Caption = 'Faktu-Daten berichtigen'
          OnClick = FaktuDatenBerichtigenClick
        end
        object DeAktivierenKundenvonCSVDatei1: TMenuItem
          Caption = 'De-/Aktivieren Kunden (von CSV Datei)'
          OnClick = DeAktivierenKundenvonCSVDatei1Click
        end
        object ListederINAktivenPCs1: TMenuItem
          Caption = 'Liste der INAktiven PCs'
          OnClick = ListederINAktivenPCs1Click
        end
        object InhaltPCNet: TMenuItem
          Caption = 'Inhalt PCNet-Datei'
          OnClick = InhaltPCNetClick
        end
        object Inhalt1: TMenuItem
          Caption = 'Inhalt AuftragPostenType'
          OnClick = Inhalt1Click
        end
        object Prognose1: TMenuItem
          Caption = 'Prognose'
          object PrognosePIListe2: TMenuItem
            Caption = 'PI-Liste'
            OnClick = PrognosePIListe2Click
          end
          object Zeitraum1: TMenuItem
            Caption = 'Zeitraum'
            OnClick = Zeitraum1Click
          end
          object Prognosereparieren1: TMenuItem
            Caption = 'Prognose reparieren'
            OnClick = Prognosereparieren1Click
          end
        end
        object DatenCheck1: TMenuItem
          Caption = 'Daten-Check'
          OnClick = DatenCheck1Click
        end
        object RGAnlagesimulieren1: TMenuItem
          Caption = 'RG-Anlage simulieren'
          OnClick = RGAnlagesimulieren1Click
        end
        object PIpruefen: TMenuItem
          Caption = 'PI-Info '
          OnClick = PIpruefenClick
        end
        object DBKundeninitialsieren1: TMenuItem
          Caption = 'DB-Kunden initialsieren'
          OnClick = DBKundeninitialsieren1Click
        end
        object ErstellefehlendeProbenausDBDaten1: TMenuItem
          Caption = 'Erstelle fehlende Proben aus DB-Daten'
          OnClick = ErstellefehlendeProbenausDBDaten1Click
        end
        object DoppelteProbenstzesuchen1: TMenuItem
          Caption = 'Doppelte suchen'
          OnClick = DoppelteProbenstzesuchen1Click
        end
        object ReorgCheck1: TMenuItem
          Caption = 'Reorg-Check'
          OnClick = ReorgCheck1Click
        end
        object Lsch1: TMenuItem
          Caption = 'Deaktiviere Kunden '
          OnClick = Lsch1Click
        end
      end
      object PIInAusLabImport1: TMenuItem
        Caption = 'PI In/Aus Lab Import'
        OnClick = PIInAusLabImport1Click
      end
      object EvalPerformanceInfo1: TMenuItem
        Caption = 'Fehlende Performance-Info-DB-Eintr'#228'ge anlegen  '
        Hint = 
          'Pr'#252'ft, ob f'#252'r die Ladis-Pruefs'#228'tze in der PerformanceInfo-Tabell' +
          'e Eintr'#228'ge vorhanden sind. Falls nicht, werden sie angelegt.'
        Visible = False
        OnClick = EvalPerformanceInfo1Click
      end
      object mnDBAuswahl: TMenuItem
        Caption = 'DB-Auswahl'
        object mnTestDB: TMenuItem
          AutoCheck = True
          Caption = 'Test'
          Checked = True
          GroupIndex = 1
          RadioItem = True
          OnClick = mnTestDBClick
        end
        object mnProduktionDB: TMenuItem
          AutoCheck = True
          Caption = 'Produktion'
          GroupIndex = 1
          RadioItem = True
          OnClick = mnProduktionDBClick
        end
      end
      object ErzeugeXMLTestImportDaten1: TMenuItem
        Caption = 'Erzeuge XML-Test-Import-Daten'
        OnClick = ErzeugeXMLTestImportDaten1Click
      end
      object Proben1: TMenuItem
        Caption = 'Proben'
        OnClick = Proben1Click
      end
      object InitKundenXML1: TMenuItem
        Caption = 'Init Kunden-XML'
        Visible = False
        OnClick = InitKundenXML1Click
      end
      object Memorycheckonshutdown1: TMenuItem
        Caption = 'Memory check on shutdown'
        OnClick = Memorycheckonshutdown1Click
      end
    end
    object Hilfe: TMenuItem
      Caption = '&Hilfe'
      object Info: TMenuItem
        Caption = '&Info'
        OnClick = InfoClick
      end
      object PrgInfoMenu: TMenuItem
        Caption = '&Hilfesystem'
        OnClick = PrgInfoMenuClick
      end
      object LiesMich: TMenuItem
        Caption = '&Lies mich !'
        OnClick = LiesMichClick
      end
      object HilfHandbuchEingabe: TMenuItem
        Caption = 'Handb&uch'
      end
      object Sprachen1: TMenuItem
        Caption = 'Sprachen'
        OnClick = Sprachen2Click
      end
      object Leerstelleneintragen1: TMenuItem
        Caption = 'Leerstellen eintragen'
        OnClick = Sprachen3Click
      end
      object SprachenDebugFlag1: TMenuItem
        Caption = 'Sprachen-Debug-Flag'
        OnClick = SprachenDebugFlag1Click
      end
      object estExcel1: TMenuItem
        Caption = 'Excel testen'
        OnClick = mnExcelTestenClick
      end
    end
  end
  object PrinterSetupDialog1: TPrinterSetupDialog
    Left = 368
    Top = 48
  end
  object OpenDialog: TOpenDialog
    Options = [ofHideReadOnly, ofPathMustExist, ofFileMustExist, ofEnableSizing]
    Left = 304
    Top = 56
  end
  object TimerHauptMenu: TTimer
    Enabled = False
    Interval = 300000
    OnTimer = TimerHauptMenuTimer
    Left = 232
    Top = 32
  end
  object ApplicationEvents1: TApplicationEvents
    Left = 448
    Top = 56
  end
  object tmPbVersandOrdner: TJvThreadTimer
    Interval = 10000
    OnTimer = tmPbVersandOrdnerTimer
    Left = 160
    Top = 24
  end
end
