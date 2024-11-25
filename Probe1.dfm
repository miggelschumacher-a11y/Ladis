object ProbeAuswahl: TProbeAuswahl
  Left = 375
  Top = 470
  BorderIcons = [biMinimize, biHelp]
  Caption = 'Probeneingang erfassen'
  ClientHeight = 465
  ClientWidth = 687
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  KeyPreview = True
  OldCreateOrder = True
  ShowHint = True
  OnActivate = FormActivate
  OnClose = JobAustragen
  OnCreate = JobEintragen
  OnKeyDown = MerkeKeyDown
  OnResize = FormResize
  OnShortCut = FormShortCut
  PixelsPerInch = 96
  TextHeight = 13
  object TreeView: TTreeView
    Left = 0
    Top = 35
    Width = 262
    Height = 425
    ChangeDelay = 50
    HotTrack = True
    Indent = 19
    PopupMenu = PopupMenu1
    ReadOnly = True
    RightClickSelect = True
    TabOrder = 0
    TabStop = False
    OnCollapsing = TreeViewCollapsing
    OnContextPopup = TreeViewContextPopup
    OnCustomDrawItem = TreeViewCustomDrawItem
    OnDblClick = TreeViewClick
    OnExpanding = TreeViewExpanding
    OnKeyDown = MerkeKeyDown
    OnKeyPress = LInput
  end
  object Panel1: TPanel
    Left = 0
    Top = 0
    Width = 687
    Height = 33
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 1
    object HelpButton: TSpeedButton
      Left = 308
      Top = 4
      Width = 25
      Height = 25
      Hint = 'Hilfesystem aufrufen'
      Caption = '?'
      OnClick = HelpButtonClick
    end
    object EndButton: TSpeedButton
      Left = 584
      Top = 4
      Width = 25
      Height = 25
      Hint = 'Ende'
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
      OnClick = Beenden
    end
    object DruButton: TSpeedButton
      Left = 63
      Top = 4
      Width = 25
      Height = 25
      Hint = 'Berichte und Listen drucken'
      Glyph.Data = {
        66010000424D6601000000000000760000002800000014000000140000000100
        040000000000F000000000000000000000001000000000000000000000000000
        80000080000000808000800000008000800080800000C0C0C000808080000000
        FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00777777777777
        7777777700007777777777777777777700007000000000000007777700007077
        7777777777707777000070777777777777770777000070777777777777778077
        000070FF99FFFFFFFF0780770000707777777777777F70770000708700000000
        0007F07700007700FFFFFFFFFF800077000077708FFFFFFFFFF8777700007777
        788888888888877700007777778FFFFFFFFFF877000077777778FFFFFFFFFF87
        00007777777788888888888800007777777778FFFFFFFFF8000077777777778F
        FFFFFFFF00007777777777788888888800007777777777777777777700007777
        77777777777777770000}
      OnClick = DruButtonClick
      OnMouseDown = DruButtonMouseDown
    end
    object btnAbschliessen: TSpeedButton
      Left = 337
      Top = 4
      Width = 113
      Height = 25
      Hint = 'PB-Abschluss durch Scannen eines Proben-Begleitscheins  '
      Caption = 'PB versenden'
      Glyph.Data = {
        76010000424D7601000000000000760000002800000020000000100000000100
        04000000000000010000120B0000120B00001000000000000000000000000000
        800000800000008080008000000080008000808000007F7F7F00BFBFBF000000
        FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00555555555555
        555555555555555555555555555555555555555555FF55555555555559055555
        55555555577FF5555555555599905555555555557777F5555555555599905555
        555555557777FF5555555559999905555555555777777F555555559999990555
        5555557777777FF5555557990599905555555777757777F55555790555599055
        55557775555777FF5555555555599905555555555557777F5555555555559905
        555555555555777FF5555555555559905555555555555777FF55555555555579
        05555555555555777FF5555555555557905555555555555777FF555555555555
        5990555555555555577755555555555555555555555555555555}
      NumGlyphs = 2
      OnClick = btnAbschliessenClick
    end
    object SpeedButton1: TSpeedButton
      Left = 453
      Top = 4
      Width = 125
      Height = 25
      Hint = 'PB-Abschluss durch Scannen eines Proben-Begleitscheins  '
      Caption = 'PB abschlie'#223'en'
      Glyph.Data = {
        76010000424D7601000000000000760000002800000020000000100000000100
        04000000000000010000120B0000120B00001000000000000000000000000000
        800000800000008080008000000080008000808000007F7F7F00BFBFBF000000
        FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00555555555555
        555555555555555555555555555555555555555555FF55555555555559055555
        55555555577FF5555555555599905555555555557777F5555555555599905555
        555555557777FF5555555559999905555555555777777F555555559999990555
        5555557777777FF5555557990599905555555777757777F55555790555599055
        55557775555777FF5555555555599905555555555557777F5555555555559905
        555555555555777FF5555555555559905555555555555777FF55555555555579
        05555555555555777FF5555555555557905555555555555777FF555555555555
        5990555555555555577755555555555555555555555555555555}
      NumGlyphs = 2
      OnClick = SpeedButton1Click
    end
    object PiSortButton: TButton
      Left = 94
      Top = 4
      Width = 25
      Height = 25
      Hint = 'nach PI-Nummern sortieren'
      Caption = 'PI'
      TabOrder = 0
      OnClick = PiSortButtonClick
    end
    object PbSortButton: TButton
      Left = 125
      Top = 4
      Width = 25
      Height = 25
      Hint = 'nach PB-Nummern sortieren'
      Caption = 'PB'
      TabOrder = 1
      OnClick = PbSortButtonClick
    end
    object PiScanButton: TButton
      Left = 8
      Top = 4
      Width = 49
      Height = 25
      Hint = 'F2 --- Proben per Scanner aufsuchen'
      Caption = '&PI-Scan'
      TabOrder = 2
      OnClick = PIperScannersuchen1Click
    end
    object AlphaButton: TButton
      Left = 155
      Top = 4
      Width = 25
      Height = 25
      Hint = 'Kunden nach Suchbegriff sortieren'
      Caption = 'A...'
      TabOrder = 3
      OnClick = HierarchieSuch
    end
    object AnalyseButton: TButton
      Left = 186
      Top = 4
      Width = 33
      Height = 25
      Hint = 'offene Analysen'
      Caption = 'offen'
      TabOrder = 4
      OnClick = OffeneAnalysenClick
    end
    object ScannerButton: TButton
      Left = 224
      Top = 4
      Width = 39
      Height = 25
      Hint = 'F3 --- PBs per Scanner abschlie'#223'en'
      Caption = '&Scan'
      TabOrder = 5
      OnClick = PBsperScannerabschliessen1Click
    end
    object MailButton: TButton
      Left = 270
      Top = 4
      Width = 32
      Height = 25
      Hint = 'EMail mit PDF per Scanner'
      Caption = '&Mail'
      TabOrder = 6
      OnClick = allePBsundBerichtswertealsPDF1Click
    end
  end
  object PopupMenu1: TPopupMenu
    Left = 264
    Top = 40
    object ProbenAbschluss1: TMenuItem
      Caption = 'Probe abschlie'#223'en'
      OnClick = ProbenAbschluss1Click
    end
    object NeueProbe: TMenuItem
      Caption = 'Neuen Probeneingang erfassen'
      ShortCut = 45
      OnClick = NeuButtonClick
    end
    object PruefErfassen: TMenuItem
      Caption = 'Pr'#252'fergebnisse er&fassen'
      OnClick = TreeViewClick
    end
    object Aendern: TMenuItem
      Caption = 'Probendaten '#228'ndern'
      OnClick = TreeViewClick
    end
    object BeginnundEndederUntersuchung1: TMenuItem
      Caption = '&Beginn + Ende der Untersuchung'
      object StartAnalyse: TMenuItem
        Caption = 'Beginn der Analyse markieren'
        OnClick = ProbeStartenClick
      end
      object StopAnalyse: TMenuItem
        Caption = 'Ende der Analyse markieren'
        OnClick = ProbeStartenClick
      end
    end
    object Status1: TMenuItem
      Caption = '&Status einer Probe anzeigen'
      OnClick = Status1Click
    end
    object erweiterteSuchfunktionen1: TMenuItem
      Caption = 'erweiterte Suchfunktionen'
      object Schnellsuche1: TMenuItem
        Caption = 'Schnellsuche per PI oder PB'
        OnClick = Schnellsuche1Click
      end
      object FreiTextSuche: TMenuItem
        Caption = 'freie Textsuche einer Probe'
        OnClick = FreiTextSucheClick
      end
      object KuMatch: TMenuItem
        Caption = 'Kundenname suchen'
        OnClick = MatchClick
      end
      object InfoZeigen: TMenuItem
        Caption = 'Informationen anzeigen'
        OnClick = InfoZeigenClick
      end
      object SchnellsucheperPA1: TMenuItem
        Caption = 'Schnellsuche per PA'
        OnClick = SchnellsucheperPA1Click
      end
      object nfosfreinenKundenoffengeradefertig1: TMenuItem
        Caption = 'Infos f'#252'r einen Kunden (offen, gerade fertig)'
        OnClick = nfosfreinenKundenoffengeradefertig1Click
      end
    end
    object weitereFunktionen1: TMenuItem
      Caption = 'weitere Funktionen'
      object Loeschen: TMenuItem
        Caption = 'Datensatz l'#246'schen'
        OnClick = DelButtonClick
      end
      object PANummerDeaktivieren1: TMenuItem
        Caption = 'PB im Pr'#252'fauftrag deaktivieren'
        OnClick = PANummerAendern1Click
      end
      object PANummerAendern1: TMenuItem
        Caption = 'PA-Nummer '#228'ndern'
        OnClick = PANummerAendern1Click
      end
      object PANummerKundenzuordnungndern1: TMenuItem
        Caption = 'PA-Nr Kundenzuordnung '#228'ndern'
        OnClick = PANummerKundenzuordnungndern1Click
      end
      object PIwiederOeffnen1: TMenuItem
        Caption = 'PI wieder '#246'ffnen'
        OnClick = PIwiederOeffnen1Click
      end
      object PIWiederoeffnenMitFrage: TMenuItem
        Caption = 'PI wieder '#246'ffnen mit Frage'
        Visible = False
        OnClick = PBwiederOeffnen1Click
      end
      object PBwiederOeffnen1: TMenuItem
        Caption = 'PB wieder '#246'ffnen'
        OnClick = PBwiederOeffnen1Click
      end
      object PBwiederoeffnenMitFrage: TMenuItem
        Caption = 'PB wieder '#246'ffnen mit Frage'
        OnClick = PBwiederOeffnen1Click
      end
      object PIanderemKundenzuordnen1: TMenuItem
        Caption = 'PI anderem Kunden zuordnen'
        OnClick = PIanderemKundenzuordnen1Click
      end
      object Herkunftslandndern1: TMenuItem
        Caption = 'Herkunftsland '#228'ndern'
        OnClick = Herkunftslandndern1Click
      end
      object doppeltePisuchen1: TMenuItem
        Caption = 'doppelte PI suchen/korrigieren'
        OnClick = doppeltePisuchen1Click
      end
      object ArchivReorganisieren: TMenuItem
        Caption = 'ein Monatsarchiv reorganisieren'
        OnClick = ArchivReorganisierenClick
      end
      object KonsistenzprfungbeilfdProben1: TMenuItem
        Caption = 'Konsistenzpr'#252'fung bei lfd. Proben'
        OnClick = KonsistenzprfungbeilfdProben1Click
      end
      object KonsistenzprfungbeiarchvProben1: TMenuItem
        Caption = 'Konsistenzpr'#252'fung bei archv.  Proben'
        OnClick = KonsistenzprfungbeiarchvProben1Click
      end
      object PBsperScannerabschliessen1: TMenuItem
        Caption = 'PBs per Scanner abschlie'#223'en'
        OnClick = PBsperScannerabschliessen1Click
      end
      object PIperScannersuchen1: TMenuItem
        Caption = 'PI per S&canner aufrufen'
        OnClick = PIperScannersuchen1Click
      end
    end
    object PVZusatzfunktionen1: TMenuItem
      Caption = 'PV-Zusatzfunktionen'
      object diesePValsPIbernehmen1: TMenuItem
        Caption = 'diese PV als PI '#252'bernehmen'
        OnClick = diesePValsPIbernehmen1Click
      end
      object ListederoffenenPVerstellen1: TMenuItem
        Caption = 'Liste der offenen PV erstellen'
        OnClick = ListederoffenenPVerstellen1Click
      end
    end
    object APIalsPIbernehmen1: TMenuItem
      Caption = 'API als PI '#252'bernehmen'
      OnClick = APIalsPIbernehmen1Click
    end
    object mnCSM: TMenuItem
      Caption = 'CSM'
      OnClick = mnCSMClick
    end
    object N2: TMenuItem
      Caption = '-'
    end
    object Pruefauftragdrucken1: TMenuItem
      Caption = 'Pr'#252'fauftr'#228'ge drucken'
      Visible = False
      object Pruefauftraege1: TMenuItem
        Caption = 'Pr'#252'fauftr'#228'ge drucken'
        OnClick = Pruefauftragdrucken1Click
      end
      object FaktuPruefauftraege1: TMenuItem
        Caption = 'Pr'#252'fauftr'#228'ge mit Faktu-Abschlu'#223' drucken'
        OnClick = Pruefauftragdrucken1Click
      end
    end
    object Prfberichtezusammenfassen1: TMenuItem
      Caption = 'Offene Pr'#252'fberichte drucken...'
      object PopPruefberichteBrief: TMenuItem
        Caption = 'auf Drucker mit Briefpapier'
        OnClick = PopPruefberichteOffenClick
      end
      object PopPruefberichtePdf: TMenuItem
        Caption = 'als PDF-Datei speichern'
        OnClick = PopPruefberichteOffenClick
      end
      object PopPruefberichteFax: TMenuItem
        Caption = 'per Fax absenden'
        OnClick = PopPruefberichteOffenClick
      end
    end
    object PrfberichteeinerProbe1: TMenuItem
      Caption = 'Pr'#252'fberichte einer Probe...'
      object PopPruefberichtBrief: TMenuItem
        Caption = 'auf Drucker mit Briefpapier'
        OnClick = PopPruefberichtBriefClick
      end
      object PopPruefberichtPDF: TMenuItem
        Caption = 'als PDF-Datei speichern'
        OnClick = PopPruefberichtBriefClick
      end
      object PopPruefberichtFax: TMenuItem
        Caption = 'per Fax absenden'
        OnClick = PopPruefberichtBriefClick
      end
      object AndereKundennummer: TMenuItem
        Caption = 'mit anderer Kundennummer'
        OnClick = PopPruefberichtBriefClick
      end
      object PopPruefberichtOut: TMenuItem
        Caption = 'in Ausgabedatei schreiben'
        OnClick = PopPruefberichtBriefClick
      end
      object ZusammenfassendeBeurteilung1: TMenuItem
        Caption = 'zusammenfassende Beurteilung'
        OnClick = ZusammenfassendeBeurteilung1Click
      end
      object allePBsundBerichtswertealsPDF1: TMenuItem
        Caption = 'alle PBs und Berichtswerte als PDF'
        OnClick = allePBsundBerichtswertealsPDF1Click
      end
    end
    object Listedrucken1: TMenuItem
      Caption = 'Probenbegleitschein / Statistiken'
      object PopProbenEingangsbeleg: TMenuItem
        Caption = 'Beleg der Probeneing'#228'nge'
        Visible = False
        OnClick = PopProbenEingangsbelegClick
      end
      object PopProbenBegleitschein: TMenuItem
        Caption = 'Proben-Begleitschein als Laufzettel'
        OnClick = PopProbenBegleitscheinClick
      end
    end
    object N1: TMenuItem
      Caption = '-'
    end
    object Sortierung1: TMenuItem
      Caption = 'Sortierung der Anzeige'
      object HierarchischeDarstellung1: TMenuItem
        Caption = 'Kunde, PI-Nummer, PB-Nummer'
        ShortCut = 16459
        OnClick = HierarchieNum
      end
      object AlphaKundePINummerPBNummer1: TMenuItem
        Caption = 'Alpha-Kunde, PI-Nummer, PB-Nr.'
        ShortCut = 16449
        OnClick = HierarchieSuch
      end
      object PiSort: TMenuItem
        Caption = 'nach PI-Nummern sortiert'
        ShortCut = 16457
        OnClick = PiSortClick
      end
      object PBSort: TMenuItem
        Caption = 'nach PB-Nummern sortiert'
        ShortCut = 16450
        OnClick = PbSortClick
      end
      object OffeneAnalysen: TMenuItem
        Caption = 'offene Analysen zeigen'
        ShortCut = 16463
        OnClick = OffeneAnalysenClick
      end
    end
    object N3: TMenuItem
      Caption = '-'
    end
    object Aktualisieren1: TMenuItem
      Caption = 'Aktualisieren'
      ShortCut = 116
      OnClick = AnzeigeRefresh
    end
    object MEnde: TMenuItem
      Caption = 'Beenden'
      ShortCut = 27
      OnClick = Beenden
    end
  end
end
