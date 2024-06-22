object AnalyseDef: TAnalyseDef
  Left = 364
  Top = 467
  BorderIcons = [biSystemMenu, biMinimize, biHelp]
  BorderStyle = bsSingle
  Caption = 'Eingabe/Korrektur einer Analyse / eines Pr'#252'fauftrags'
  ClientHeight = 671
  ClientWidth = 998
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = True
  ShowHint = True
  OnActivate = FormActivate
  OnClose = JobAustragen
  OnCreate = JobEintragen
  OnDestroy = FormDestroy
  OnDeactivate = FormDeactivate
  OnKeyDown = MerkeKeyDown
  OnKeyPress = LInput
  PixelsPerInch = 96
  TextHeight = 13
  object DrButton: TSpeedButton
    Left = 839
    Top = 8
    Width = 25
    Height = 25
    Hint = 'Datensatz drucken|Datensatz drucken, rechte Maustaste = Hardcopy'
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
    OnClick = DrButtonClick
    OnMouseDown = ButtonMouseDown
  end
  object StatusZeile: TStatusBar
    Left = 0
    Top = 652
    Width = 998
    Height = 19
    Panels = <
      item
        Width = 80
      end
      item
        Width = 640
      end
      item
        Width = 236
      end>
    SizeGrip = False
    ExplicitTop = 645
  end
  object JvPanel2: TJvPanel
    Left = 0
    Top = 0
    Width = 998
    Height = 75
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 1
    object AlteNr: TLabel
      Left = 512
      Top = 8
      Width = 34
      Height = 13
      Caption = 'alte Nr.'
    end
    object HelpButton: TSpeedButton
      Left = 870
      Top = 8
      Width = 25
      Height = 25
      Caption = '?'
      OnClick = HelpButtonClick
    end
    object LabBez1: TLabel
      Left = 8
      Top = 7
      Width = 58
      Height = 13
      Caption = 'Oberbegriff :'
      FocusControl = Kuerzel
    end
    object Label1: TLabel
      Left = 352
      Top = 7
      Width = 44
      Height = 13
      Caption = 'Kurztext :'
      FocusControl = Kuerzel
    end
    object Label12: TLabel
      Left = 8
      Top = 51
      Width = 69
      Height = 13
      Caption = 'Beschreib. (E):'
      FocusControl = Kuerzel
    end
    object Label2: TLabel
      Left = 8
      Top = 31
      Width = 68
      Height = 13
      Caption = 'Beschreibung:'
      FocusControl = Kuerzel
    end
    object Label3: TLabel
      Left = 664
      Top = 11
      Width = 101
      Height = 13
      Caption = 'Anzahl der Pr'#252'fwerte:'
      PopupMenu = AnzahlWertePopupMenu
      OnDblClick = FreigabePruefenClick
    end
    object Label6: TLabel
      Left = 512
      Top = 32
      Width = 80
      Height = 13
      Caption = 'Produkt-Struktur:'
      PopupMenu = StrukturPopupMenu
      OnDblClick = StrukturLabelDblClick
    end
    object SpeedButton1: TSpeedButton
      Left = 744
      Top = 45
      Width = 80
      Height = 21
      Hint = 
        '|kopiert die aktuelle Zeile in die n'#228'chste Zeile, falls diese ko' +
        'mplett leer ist'
      Caption = '&Zeile kopieren'
      OnClick = SpeedButton1Click
    end
    object StrukturLabel: TLabel
      Left = 512
      Top = 48
      Width = 6
      Height = 13
      Caption = '1'
      PopupMenu = StrukturPopupMenu
      OnDblClick = StrukturLabelDblClick
    end
    object SuchButton: TSpeedButton
      Left = 841
      Top = 45
      Width = 55
      Height = 21
      Caption = '&Suchen'
      OnClick = TeilStringDblClick
    end
    object AnzahlWerte: TEdit
      Left = 778
      Top = 8
      Width = 30
      Height = 21
      Hint = '|Zahl der Pr'#252'fwerte (Tabellengr'#246#223'e)'
      AutoSize = False
      MaxLength = 16
      PopupMenu = AnzahlWertePopupMenu
      TabOrder = 0
      OnExit = AnzahlWerteExit
      OnKeyDown = MerkeKeyDown
      OnKeyPress = LInput
    end
    object BeschreibungD: TEdit
      Left = 80
      Top = 27
      Width = 409
      Height = 20
      Hint = '|erscheint im Pr'#252'fbericht als Untersuchungsauftrag'
      AutoSize = False
      TabOrder = 1
      OnKeyDown = MerkeKeyDown
      OnKeyPress = LInput
    end
    object BeschreibungE: TEdit
      Left = 80
      Top = 48
      Width = 409
      Height = 20
      Hint = '|erscheint im Pr'#252'fbericht als Untersuchungsauftrag (englisch)'
      AutoSize = False
      TabOrder = 2
      OnKeyDown = MerkeKeyDown
      OnKeyPress = LInput
    end
    object Kuerzel: TEdit
      Left = 80
      Top = 4
      Width = 217
      Height = 21
      Hint = '|wird zur alphabetischen Suche und in '#220'bersichten benutzt'
      AutoSize = False
      TabOrder = 3
      OnKeyDown = MerkeKeyDown
      OnKeyPress = LInput
    end
    object Kurztext: TEdit
      Left = 400
      Top = 4
      Width = 89
      Height = 21
      AutoSize = False
      MaxLength = 10
      TabOrder = 4
      OnKeyDown = MerkeKeyDown
      OnKeyPress = LInput
    end
  end
  object JvPageControl1: TJvPageControl
    Left = 0
    Top = 75
    Width = 998
    Height = 577
    ActivePage = TabSheet1
    Align = alClient
    TabOrder = 2
    ExplicitHeight = 570
    object TabSheet1: TTabSheet
      Caption = 'Standard'
      ExplicitHeight = 542
      object JvPanel1: TJvPanel
        Left = 0
        Top = 0
        Width = 990
        Height = 549
        Align = alClient
        TabOrder = 0
        ExplicitHeight = 542
        object ImportButton: TSpeedButton
          Left = 417
          Top = 513
          Width = 41
          Height = 25
          Caption = 'Import'
          OnClick = ImportButtonClick
        end
        object Label10: TLabel
          Left = 5
          Top = 467
          Width = 141
          Height = 13
          Caption = 'Standardunterauftragnehmer :'
        end
        object Label13: TLabel
          Left = 557
          Top = 285
          Width = 65
          Height = 13
          Caption = 'Laborbereich:'
        end
        object Label15: TLabel
          Left = 557
          Top = 347
          Width = 77
          Height = 13
          Caption = 'letzte '#196'nderung:'
        end
        object Label16: TLabel
          Left = 557
          Top = 310
          Width = 119
          Height = 13
          Caption = 'ben'#246'tigte Probenmenge :'
        end
        object Label17: TLabel
          Left = 709
          Top = 353
          Width = 3
          Height = 13
        end
        object Label18: TLabel
          Left = 557
          Top = 329
          Width = 82
          Height = 13
          Caption = 'neu angelegt am:'
        end
        object Label19: TLabel
          Left = 709
          Top = 336
          Width = 3
          Height = 13
        end
        object Label20: TLabel
          Left = 557
          Top = 259
          Width = 167
          Height = 13
          Caption = 'Minimum-Dauer der Untersuchung :'
        end
        object Label21: TLabel
          Left = 763
          Top = 258
          Width = 25
          Height = 13
          Caption = 'Tage'
        end
        object Label24: TLabel
          Left = 557
          Top = 376
          Width = 81
          Height = 13
          Caption = 'Maxwert-Titel DE'
        end
        object Label25: TLabel
          Left = 557
          Top = 398
          Width = 81
          Height = 13
          Caption = 'Maxwert-Titel EN'
        end
        object Label26: TLabel
          Left = 49
          Top = 445
          Width = 137
          Height = 13
          Caption = 'Anzahl Probenbegleitscheine'
        end
        object Label4: TLabel
          Left = 189
          Top = 208
          Width = 109
          Height = 13
          Caption = 'Darstellung der Werte :'
        end
        object Label5: TLabel
          Left = 557
          Top = 208
          Width = 100
          Height = 13
          Caption = 'Darstellung Ergebnis:'
        end
        object Label7: TLabel
          Left = 557
          Top = 235
          Width = 169
          Height = 13
          Caption = 'Standard-Dauer der Untersuchung :'
        end
        object Label8: TLabel
          Left = 763
          Top = 235
          Width = 25
          Height = 13
          Caption = 'Tage'
        end
        object AdditionalInfoBox: TCheckBox
          Left = 4
          Top = 223
          Width = 154
          Height = 17
          Hint = 
            '|ein zus'#228'tzlicher formloser Pr'#252'fbericht (AI) wird als PDF erstel' +
            'lt und gespeichert'
          Caption = 'Additional Information (PDF)'
          TabOrder = 0
        end
        object AkkreditiertBox: TCheckBox
          Left = 4
          Top = 241
          Width = 178
          Height = 17
          Hint = 
            '|akkreditiert in den Methoden, die als Akkreditiert eingestuft s' +
            'ind (siehe Methodeneingabe). Gilt als UND-Verkn'#252'pfung!'
          Caption = 'Akkreditiert, falls Methoden acc'
          TabOrder = 1
        end
        object btnWirkstoff: TJvBitBtn
          Left = 557
          Top = 462
          Width = 69
          Height = 21
          Caption = 'Wirkstoff'
          TabOrder = 2
          OnClick = btnWirkstoffClick
        end
        object Button1: TButton
          Left = 473
          Top = 513
          Width = 161
          Height = 25
          Caption = 'Neue Version anlegen'
          TabOrder = 3
          OnClick = Button1Click
        end
        object cbBGNichtaufAB: TCheckBox
          Left = 245
          Top = 383
          Width = 241
          Height = 24
          Hint = 
            '|im Pr'#252'fbericht werden die nicht ausgef'#252'llten Werte nicht gedruc' +
            'kt'
          Caption = 'BG erscheinen NICHTauf Auftragsbest'#228'tigung'
          TabOrder = 4
        end
        object chbLetzteTermin: TDBCheckBox
          Left = 4
          Top = 364
          Width = 141
          Height = 17
          Caption = 'Letzter Termin'
          DataField = 'LetzterTermin'
          DataSource = srcAnalyse
          TabOrder = 5
          ValueChecked = '1'
          ValueUnchecked = '0'
        end
        object chbPflichtWS: TCheckBox
          Left = 753
          Top = 465
          Width = 108
          Height = 17
          Hint = 
            'Wenn die Analyse in einer Probe verwendet wird, muss ihr ein Wir' +
            'kstoff zugwiesen werden.'
          Caption = 'Wirkstoff-Pflichtig '
          TabOrder = 6
        end
        object chbPollenanalyse: TCheckBox
          Left = 4
          Top = 331
          Width = 178
          Height = 17
          Hint = 'Referenz zu Pollenanalysen erlauben  '
          Caption = 'Pollenanalyse'
          TabOrder = 7
        end
        object Dauer: TEdit
          Left = 845
          Top = 232
          Width = 47
          Height = 21
          Hint = 'Std:Min|in der Form Stunden:Minuten (hh:mm) eintragen'
          AutoSize = False
          TabOrder = 8
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
        object DauerTage: TEdit
          Left = 732
          Top = 232
          Width = 25
          Height = 21
          Hint = '|in Tagen'
          AutoSize = False
          TabOrder = 9
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
        object DauerTageMin: TEdit
          Left = 732
          Top = 255
          Width = 25
          Height = 21
          Hint = '|in Tagen'
          AutoSize = False
          TabOrder = 10
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
        object DBComboBox1: TDBComboBox
          Left = 5
          Top = 440
          Width = 38
          Height = 21
          Style = csDropDownList
          DataField = 'DruckeProbenBegleitschein'
          DataSource = srcAnalyse
          Items.Strings = (
            '0'
            '1'
            '2')
          TabOrder = 11
        end
        object edMaxwertTitel: TJvEdit
          Left = 709
          Top = 369
          Width = 79
          Height = 21
          Hint = 'Max.-L'#228'nge: 10 Zeichen'
          MaxLength = 10
          TabOrder = 12
          DataConnector.DataSource = srcAnalyse
          DataConnector.DataField = 'MaxLevelTitelDE'
        end
        object edWirkstoff: TJvEdit
          Left = 628
          Top = 462
          Width = 121
          Height = 21
          EmptyValue = 'Wirkstoff'
          TabOrder = 13
          OnExit = edWirkstoffExit
        end
        object EinwaageButton: TButton
          Left = 25
          Top = 513
          Width = 65
          Height = 25
          Hint = '|zur Eingabe der Einwaage-Textvorgabe'
          Caption = 'Einwaage'
          TabOrder = 14
          OnClick = EinwaageButtonClick
        end
        object ErgebnisDarstellung: TComboBox
          Left = 663
          Top = 205
          Width = 230
          Height = 21
          Hint = 
            '|Codierung, wie die Darstellung des Ergebnisses (Resultat, Bewer' +
            'tung) sein soll'
          DropDownCount = 11
          TabOrder = 15
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
        object ErrButton: TButton
          Left = 737
          Top = 513
          Width = 75
          Height = 25
          Hint = 'nicht speichern|Datensatz nicht speichern, '#196'nderungen verwerfen'
          Caption = 'Abbrechen'
          TabOrder = 16
          OnClick = Abbruch
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
          OnMouseDown = ButtonMouseDown
        end
        object InlandAktivBox: TCheckBox
          Left = 4
          Top = 204
          Width = 66
          Height = 17
          Hint = 
            '|stillgelegte Pr'#252'fmethoden k'#246'nnen deaktiviert werden: hier f'#252'r d' +
            'eutsche Kunden'
          Caption = 'aktiviert'
          TabOrder = 17
        end
        object JvDBCheckBox1: TJvDBCheckBox
          Left = 4
          Top = 382
          Width = 97
          Height = 17
          Caption = 'Bruker'
          DataField = 'Bruker'
          DataSource = srcAnalyse
          TabOrder = 18
          ValueChecked = '1'
          ValueUnchecked = '0'
        end
        object JvEdit1: TJvEdit
          Left = 709
          Top = 392
          Width = 79
          Height = 21
          Hint = 'Max.-L'#228'nge: 10 Zeichen'
          MaxLength = 10
          TabOrder = 19
          DataConnector.DataSource = srcAnalyse
          DataConnector.DataField = 'MaxLevelTitelEN'
        end
        object LaborGruppe: TComboBox
          Left = 709
          Top = 280
          Width = 183
          Height = 21
          Hint = '|zur Einteilung in Laborbereiche'
          DropDownCount = 13
          TabOrder = 20
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
        object NotizenButton: TButton
          Left = 257
          Top = 513
          Width = 65
          Height = 25
          Hint = '|zur Eingabe von Notizen zu dieser Analysendefinition'
          Caption = 'Notizen'
          TabOrder = 21
          OnClick = NotizenButtonClick
        end
        object NurEingetrageneWerteBox: TCheckBox
          Left = 4
          Top = 313
          Width = 178
          Height = 17
          Hint = 
            '|im Pr'#252'fbericht werden die nicht ausgef'#252'llten Werte nicht gedruc' +
            'kt'
          Caption = 'nur eingetragene Werte drucken'
          TabOrder = 22
        end
        object OkButton: TButton
          Left = 649
          Top = 513
          Width = 75
          Height = 25
          Hint = 
            'speichern und verlassen|Datensatz abspeichern und Eingabe verlas' +
            'sen'
          Caption = 'OK'
          TabOrder = 23
          OnClick = Fertig
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
          OnMouseDown = ButtonMouseDown
        end
        object PreisBox: TGroupBox
          Left = 237
          Top = 232
          Width = 297
          Height = 170
          Caption = 'Preise dieser Analyse:'
          TabOrder = 24
          object Label9: TLabel
            Left = 8
            Top = 31
            Width = 56
            Height = 13
            Caption = 'Listenpreis :'
          end
          object Label11: TLabel
            Left = 8
            Top = 55
            Width = 62
            Height = 13
            Caption = 'Sonderpreis :'
          end
          object Label14: TLabel
            Left = 8
            Top = 80
            Width = 60
            Height = 13
            Caption = 'max. Rabatt:'
          end
          object Label22: TLabel
            Left = 8
            Top = 104
            Width = 57
            Height = 13
            Caption = 'Preis-Kat.2 :'
          end
          object Label23: TLabel
            Left = 8
            Top = 127
            Width = 57
            Height = 13
            Caption = 'Preis-Kat.4 :'
          end
          object VK1: TEdit
            Left = 72
            Top = 28
            Width = 55
            Height = 21
            Hint = '|VK-Preis 1.Spalte in EUR'
            AutoSize = False
            TabOrder = 0
            OnKeyDown = MerkeKeyDown
            OnKeyPress = LInput
          end
          object VK3: TEdit
            Left = 72
            Top = 52
            Width = 55
            Height = 21
            Hint = '|VK-Preis 3.Spalte in EUR'
            AutoSize = False
            TabOrder = 1
            OnKeyDown = MerkeKeyDown
            OnKeyPress = LInput
          end
          object MaxRabatt: TEdit
            Left = 72
            Top = 76
            Width = 55
            Height = 21
            Hint = '|z.B. 15% bei Pestiziden'
            AutoSize = False
            TabOrder = 2
            OnKeyDown = MerkeKeyDown
            OnKeyPress = LInput
          end
          object KostenGrid: TStringGrid
            Left = 136
            Top = 10
            Width = 134
            Height = 126
            ColCount = 2
            DefaultRowHeight = 19
            FixedCols = 0
            RowCount = 6
            Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRangeSelect, goEditing]
            ScrollBars = ssNone
            TabOrder = 4
          end
          object VK2: TEdit
            Left = 72
            Top = 101
            Width = 55
            Height = 21
            Hint = '|VK-Preis 2.Spalte in EUR'
            AutoSize = False
            TabOrder = 3
            OnKeyDown = MerkeKeyDown
            OnKeyPress = LInput
          end
          object edVk4: TEdit
            Left = 72
            Top = 125
            Width = 55
            Height = 21
            Hint = '|VK-Preis 2.Spalte in EUR'
            AutoSize = False
            TabOrder = 5
            OnKeyDown = MerkeKeyDown
            OnKeyPress = LInput
          end
        end
        object ProbenMenge: TEdit
          Left = 709
          Top = 306
          Width = 47
          Height = 23
          Hint = '|in Gramm, z.B. 20'
          AutoSize = False
          TabOrder = 25
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
        object ProbenscheinBox: TCheckBox
          Left = 4
          Top = 259
          Width = 126
          Height = 17
          Hint = '|druckt im Proben-Begleitschein die Min/Max/Sollwerte aus'
          Caption = 'Min/Max/Soll drucken'
          TabOrder = 26
          OnClick = ProbenscheinBoxClick
        end
        object ProbenscheinEinzSpltBox: TCheckBox
          Left = 4
          Top = 277
          Width = 202
          Height = 17
          Hint = '|druckt im Proben-Begleitschein die Min/Max/Sollwerte aus'
          Caption = 'Probenbegleitschein einzige Spalte'
          TabOrder = 27
          OnClick = ProbenscheinEinzSpltBoxClick
        end
        object Ruecksprache: TCheckBox
          Left = 76
          Top = 205
          Width = 107
          Height = 17
          Caption = 'Freig. m. R'#252'ckspr.'
          TabOrder = 28
        end
        object SaveButton: TButton
          Left = 825
          Top = 513
          Width = 75
          Height = 25
          Hint = 'zwischenspeichern|Datensatz zwischendurch abspeichern'
          Caption = #220'bernehmen'
          TabOrder = 29
          OnClick = SaveButtonClick
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
          OnMouseDown = ButtonMouseDown
        end
        object StdUAuftragnehmer: TComboBox
          Left = 5
          Top = 482
          Width = 145
          Height = 21
          TabOrder = 30
        end
        object TeilString: TStringGrid
          Left = 5
          Top = 5
          Width = 952
          Height = 193
          ColCount = 14
          DefaultColWidth = 120
          DefaultRowHeight = 16
          RowCount = 21
          Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goEditing, goAlwaysShowEditor, goThumbTracking]
          TabOrder = 31
          OnDblClick = TeilStringDblClick
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
          OnSelectCell = TeilStringSelectCell
          ColWidths = (
            23
            159
            150
            58
            54
            48
            42
            34
            30
            49
            78
            28
            26
            27)
        end
        object UnterauftragBox: TCheckBox
          Left = 4
          Top = 295
          Width = 130
          Height = 17
          Hint = '|setzt das Feld Unterauftragsvergabe im Pr'#252'fauftrag automatisch'
          Caption = 'Unterauftragsvergabe'
          TabOrder = 32
          OnClick = UnterauftragBoxClick
        end
        object UnterauftragnehmerButton: TButton
          Left = 105
          Top = 513
          Width = 137
          Height = 25
          Hint = 
            '|zur Eingabe der Unterauftragnehmer, wird auf dem Probenbegleits' +
            'chein angedruckt'
          Caption = 'Unterauftragnehmer Info'
          TabOrder = 33
          OnClick = UnterauftragnehmerButtonClick
        end
        object WerteDarstellung: TComboBox
          Left = 301
          Top = 205
          Width = 209
          Height = 21
          Hint = 
            '|Codierung, wie die Darstellung der einzelnen Pr'#252'fwerte sein sol' +
            'l'
          DropDownCount = 11
          TabOrder = 34
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
        object JvDBCheckBox2: TJvDBCheckBox
          Left = 4
          Top = 348
          Width = 97
          Height = 17
          Caption = 'Pollen z'#228'hlen'
          DataField = 'Pollenzaehlung'
          DataSource = srcAnalyse
          TabOrder = 35
          ValueChecked = '1'
          ValueUnchecked = '0'
        end
        object JvDBCheckBox3: TJvDBCheckBox
          Left = 4
          Top = 398
          Width = 238
          Height = 19
          Caption = 'Check ohne Befund'
          DataField = 'CheckOhneBefund'
          DataSource = srcAnalyse
          TabOrder = 36
          ValueChecked = '1'
          ValueUnchecked = '0'
        end
        object JvDBCheckBox4: TJvDBCheckBox
          Left = 4
          Top = 415
          Width = 126
          Height = 19
          Caption = 'Honeytrace'
          DataField = 'Honeytrace'
          DataSource = srcAnalyse
          TabOrder = 37
          ValueChecked = '1'
          ValueUnchecked = '0'
        end
      end
    end
    object TabSheet2: TTabSheet
      Caption = 'Probenbegleitschein Vorblatt'
      ImageIndex = 1
      ExplicitHeight = 542
      object JvPanel4: TJvPanel
        Left = 0
        Top = 0
        Width = 990
        Height = 549
        Align = alClient
        BevelOuter = bvNone
        TabOrder = 0
        ExplicitHeight = 542
        object JvPanel5: TJvPanel
          Left = 0
          Top = 0
          Width = 990
          Height = 549
          Align = alClient
          BevelOuter = bvNone
          TabOrder = 0
          ExplicitHeight = 542
          object pnLeft: TJvPanel
            AlignWithMargins = True
            Left = 0
            Top = 0
            Width = 990
            Height = 549
            Margins.Left = 0
            Margins.Top = 0
            Margins.Right = 0
            Margins.Bottom = 0
            HotTrackFont.Charset = DEFAULT_CHARSET
            HotTrackFont.Color = clWindowText
            HotTrackFont.Height = -11
            HotTrackFont.Name = 'Tahoma'
            HotTrackFont.Style = []
            Align = alClient
            BevelOuter = bvNone
            Caption = 'Kein Vorblatt'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -24
            Font.Name = 'MS Sans Serif'
            Font.Style = [fsBold]
            ParentFont = False
            TabOrder = 0
            ExplicitHeight = 542
            object imgVorblatt: TJvDBImage
              AlignWithMargins = True
              Left = 5
              Top = 35
              Width = 980
              Height = 509
              Margins.Left = 5
              Margins.Top = 5
              Margins.Right = 5
              Margins.Bottom = 5
              Align = alClient
              BorderStyle = bsNone
              DataField = 'VorblattImg'
              DataSource = srcVorblatt
              TabOrder = 0
              OnGetGraphicClass = imgVorblattGetGraphicClass
              ExplicitHeight = 502
            end
            object pnProbe: TJvPanel
              AlignWithMargins = True
              Left = 0
              Top = 0
              Width = 990
              Height = 30
              Margins.Left = 0
              Margins.Top = 0
              Margins.Right = 0
              Margins.Bottom = 0
              HotTrackFont.Charset = DEFAULT_CHARSET
              HotTrackFont.Color = clWindowText
              HotTrackFont.Height = -11
              HotTrackFont.Name = 'Tahoma'
              HotTrackFont.Style = []
              Align = alTop
              BevelOuter = bvNone
              TabOrder = 1
              object btnVorblattZuweisen: TButton
                Left = 107
                Top = 2
                Width = 75
                Height = 25
                Hint = 'Sie ben'#246'tigen Berechtigung 284'
                Caption = 'Ausw'#228'hlen'
                Font.Charset = DEFAULT_CHARSET
                Font.Color = clWindowText
                Font.Height = -11
                Font.Name = 'MS Sans Serif'
                Font.Style = []
                ParentFont = False
                TabOrder = 0
                OnClick = btnVorblattZuweisenClick
              end
              object btnVorblattEntfernen: TButton
                Left = 32
                Top = 2
                Width = 75
                Height = 25
                Hint = 'Sie ben'#246'tigen Berechtigung 284'
                Caption = 'Entfernen'
                Font.Charset = DEFAULT_CHARSET
                Font.Color = clWindowText
                Font.Height = -11
                Font.Name = 'MS Sans Serif'
                Font.Style = []
                ParentFont = False
                TabOrder = 1
                OnClick = btnVorblattEntfernenClick
              end
            end
          end
        end
      end
    end
  end
  object StrukturPopupMenu: TPopupMenu
    Left = 656
    Top = 256
    object StrukturZuordnungverndern1: TMenuItem
      Caption = 'Produkt-Struktur-Zuordnung ver'#228'ndern'
      OnClick = StrukturLabelDblClick
    end
  end
  object AnzahlWertePopupMenu: TPopupMenu
    Left = 760
    Top = 248
    object FreigabePruefen: TMenuItem
      Caption = 'pr'#252'fen, ob Freigabe m'#246'glich'
      OnClick = FreigabePruefenClick
    end
  end
  object srcAnalyse: TJvDataSource
    Left = 120
    Top = 272
  end
  object srcVorblatt: TJvDataSource
    OnDataChange = srcVorblattDataChange
    Left = 120
    Top = 208
  end
  object srcGridVorblatt: TJvDataSource
    Left = 448
    Top = 392
  end
end
