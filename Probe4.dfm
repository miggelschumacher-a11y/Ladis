object PruefEinzel: TPruefEinzel
  Left = 342
  Top = 538
  BorderIcons = [biSystemMenu, biMinimize, biHelp]
  BorderStyle = bsSingle
  Caption = 'Pr'#252'fwerte eintragen'
  ClientHeight = 614
  ClientWidth = 826
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  ShowHint = True
  OnActivate = FormActivate
  OnClose = JobAustragen
  OnCreate = JobEintragen
  OnDestroy = FormDestroy
  OnDeactivate = FormDeactivate
  OnKeyDown = MerkeKeyDown
  OnKeyPress = LInput
  OnShow = FormShow
  TextHeight = 13
  object HelpButton: TSpeedButton
    Left = 788
    Top = 5
    Width = 25
    Height = 25
    Caption = '?'
    OnClick = HelpButtonClick
  end
  object DrButton: TSpeedButton
    Left = 758
    Top = 5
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
    OnMouseDown = ButtonMouseDown
  end
  object NameLabel: TLabel
    Left = 8
    Top = 0
    Width = 37
    Height = 13
    Caption = 'Kunde :'
    ShowAccelChar = False
    OnDblClick = NameLabelDblClick
  end
  object DatumLabel: TLabel
    Left = 463
    Top = 0
    Width = 81
    Height = 13
    Alignment = taRightJustify
    Caption = 'Probeneingang : '
  end
  object Label2: TLabel
    Left = 8
    Top = 23
    Width = 43
    Height = 13
    Caption = 'Produkt :'
  end
  object Label3: TLabel
    Left = 8
    Top = 47
    Width = 104
    Height = 13
    Caption = 'Chargenbezeichnung:'
  end
  object PruefLabel: TLabel
    Left = 8
    Top = 72
    Width = 52
    Height = 13
    Caption = 'Pr'#252'fauftrag'
  end
  object Label5: TLabel
    Left = 137
    Top = 432
    Width = 52
    Height = 13
    Caption = 'erfasst &von'
  end
  object AbschlussLabel: TLabel
    Left = 6
    Top = 480
    Width = 60
    Height = 13
    Caption = 'Status: offen'
  end
  object SuchButton: TSpeedButton
    Left = 772
    Top = 44
    Width = 48
    Height = 22
    Caption = '&Suchen'
    OnClick = SuchButtonClick
  end
  object LVersanddatum: TLabel
    Left = 501
    Top = 416
    Width = 71
    Height = 13
    Caption = 'Versanddatum:'
  end
  object Label15: TLabel
    Left = 8
    Top = 456
    Width = 104
    Height = 13
    Caption = 'Akkreditierte Methode'
  end
  object PnlPIImLabor: TPanel
    Left = 5
    Top = 502
    Width = 325
    Height = 86
    BorderWidth = 1
    BorderStyle = bsSingle
    TabOrder = 16
    object Label7: TLabel
      Left = 5
      Top = 28
      Width = 39
      Height = 13
      Caption = 'Beginn :'
    end
    object Label8: TLabel
      Left = 7
      Top = 2
      Width = 104
      Height = 13
      Caption = 'PI im Labor von / bis :'
    end
    object Label9: TLabel
      Left = 5
      Top = 52
      Width = 31
      Height = 13
      Caption = 'Ende :'
    end
    object Label10: TLabel
      Left = 232
      Top = 55
      Width = 75
      Height = 13
      Caption = 'Personalk'#252'rzel :'
    end
    object EndePersonImLaborKuerzelBox: TComboBox
      Left = 231
      Top = 50
      Width = 78
      Height = 21
      AutoCompleteDelay = 2000
      Style = csDropDownList
      DropDownCount = 15
      TabOrder = 0
      OnKeyDown = MerkeKeyDown
    end
    object EndeDatumImLabor: TEdit
      Left = 55
      Top = 50
      Width = 73
      Height = 21
      TabOrder = 1
      OnExit = DatumChange
      OnKeyDown = MerkeKeyDown
      OnKeyPress = LInput
    end
    object BeginnZeitImLabor: TEdit
      Left = 134
      Top = 25
      Width = 49
      Height = 21
      TabOrder = 2
      OnExit = DatumChange
      OnKeyDown = MerkeKeyDown
      OnKeyPress = LInput
    end
    object EndeZeitImLabor: TEdit
      Left = 134
      Top = 50
      Width = 49
      Height = 21
      TabOrder = 3
      OnExit = DatumChange
      OnKeyDown = MerkeKeyDown
      OnKeyPress = LInput
    end
    object EndeButtonImLabor: TButton
      Left = 189
      Top = 50
      Width = 37
      Height = 21
      Caption = 'jetzt'
      TabOrder = 4
      OnClick = BeginnEndeButtonClick
    end
    object BeginnButtonImLabor: TButton
      Left = 189
      Top = 25
      Width = 37
      Height = 21
      Caption = 'jetzt'
      TabOrder = 5
      OnClick = BeginnEndeButtonClick
    end
    object BeginnPersonImLaborKuerzelBox: TComboBox
      Left = 231
      Top = 25
      Width = 78
      Height = 21
      AutoCompleteDelay = 2000
      Style = csDropDownList
      DropDownCount = 15
      TabOrder = 6
      OnKeyDown = MerkeKeyDown
    end
    object BeginnDatumImLabor: TEdit
      Left = 55
      Top = 25
      Width = 73
      Height = 21
      TabOrder = 7
      OnExit = DatumChange
      OnKeyDown = MerkeKeyDown
      OnKeyPress = LInput
    end
  end
  object StatusZeile: TStatusBar
    Left = 0
    Top = 595
    Width = 826
    Height = 19
    Panels = <
      item
        Width = 40
      end
      item
        Width = 410
      end
      item
        Width = 50
      end>
    SizeGrip = False
  end
  object OkButton: TButton
    Left = 581
    Top = 435
    Width = 75
    Height = 25
    Hint = 
      'speichern und verlassen|Datensatz abspeichern und Eingabe verlas' +
      'sen'
    Caption = 'OK'
    TabOrder = 10
    OnClick = Fertig
    OnKeyDown = MerkeKeyDown
    OnKeyPress = LInput
    OnMouseDown = ButtonMouseDown
  end
  object ErrButton: TButton
    Left = 662
    Top = 435
    Width = 75
    Height = 25
    Hint = 'nicht speichern|Datensatz nicht speichern, '#196'nderungen verwerfen'
    Caption = 'Abbrechen'
    TabOrder = 11
    OnClick = Abbruch
    OnKeyDown = MerkeKeyDown
    OnKeyPress = LInput
    OnMouseDown = ButtonMouseDown
  end
  object SaveButton: TButton
    Left = 743
    Top = 435
    Width = 75
    Height = 25
    Hint = 'zwischenspeichern|Datensatz zwischendurch abspeichern'
    Caption = #220'bernehmen'
    TabOrder = 12
    OnClick = SaveButtonClick
    OnKeyDown = MerkeKeyDown
    OnKeyPress = LInput
    OnMouseDown = ButtonMouseDown
  end
  object Produkt: TEdit
    Left = 112
    Top = 20
    Width = 121
    Height = 21
    TabOrder = 0
    OnKeyDown = MerkeKeyDown
    OnKeyPress = LInput
  end
  object ChargenKennung: TEdit
    Left = 112
    Top = 44
    Width = 433
    Height = 21
    TabOrder = 3
    OnKeyDown = MerkeKeyDown
    OnKeyPress = LInput
  end
  object PruefGrid: TStringGrid
    Left = 8
    Top = 88
    Width = 810
    Height = 177
    ColCount = 7
    DefaultColWidth = 60
    DefaultRowHeight = 18
    Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goEditing, goThumbTracking]
    PopupMenu = PopupOpen
    TabOrder = 4
    OnKeyDown = MerkeKeyDown
    OnMouseMove = PruefGridMouseMove
    OnSelectCell = PruefGridSelectCell
    RowHeights = (
      18
      18
      18
      18
      18)
  end
  object ErfassGroup: TGroupBox
    Left = 13
    Top = 271
    Width = 805
    Height = 128
    TabOrder = 5
    object KurzLabel: TLabel
      Left = 228
      Top = 15
      Width = 75
      Height = 13
      Caption = 'Personalk'#252'rzel :'
    end
    object ErgLabel: TLabel
      Left = 754
      Top = 28
      Width = 41
      Height = 13
      Alignment = taRightJustify
      Caption = 'Ergebnis'
      Color = clBtnFace
      ParentColor = False
      Transparent = False
    end
    object PbLabel: TLabel
      Left = 686
      Top = 76
      Width = 39
      Height = 13
      Caption = 'PbLabel'
    end
    object BeginnLabel: TLabel
      Left = 4
      Top = 34
      Width = 39
      Height = 13
      Caption = 'Beginn :'
    end
    object EndeLabel: TLabel
      Left = 4
      Top = 58
      Width = 31
      Height = 13
      Caption = 'Ende :'
    end
    object Label4: TLabel
      Left = 4
      Top = 15
      Width = 150
      Height = 13
      Caption = 'Untersuchung erfolgt von / bis :'
    end
    object Label1: TLabel
      Left = 475
      Top = 48
      Width = 57
      Height = 13
      Caption = '&Unterschrift:'
      FocusControl = Unterschrift
    end
    object Label6: TLabel
      Left = 5
      Top = 83
      Width = 116
      Height = 13
      Caption = 'Ergebnistext hinzuf'#252'gen:'
    end
    object Label13: TLabel
      Left = 5
      Top = 109
      Width = 72
      Height = 13
      Hint = 'Berechtigung 274'
      Caption = 'Zusatz-Info (AI)'
    end
    object Label14: TLabel
      Left = 502
      Top = 109
      Width = 48
      Height = 13
      Hint = 'Berechtigung 276'
      Caption = 'Wirkstoffe'
    end
    object ErfassBox: TCheckBox
      Left = 651
      Top = 6
      Width = 81
      Height = 17
      Alignment = taLeftJustify
      Caption = 'fertig erfasst'
      PopupMenu = PopupOpen
      TabOrder = 16
      OnClick = ErfassBoxClick
      OnContextPopup = ErfassBoxContextPopup
      OnKeyDown = MerkeKeyDown
    end
    object BeginnDatum: TEdit
      Left = 48
      Top = 30
      Width = 73
      Height = 21
      TabOrder = 0
      OnExit = DatumChange
      OnKeyDown = MerkeKeyDown
      OnKeyPress = LInput
    end
    object EndeDatum: TEdit
      Left = 48
      Top = 54
      Width = 73
      Height = 21
      TabOrder = 4
      OnExit = DatumChange
      OnKeyDown = MerkeKeyDown
      OnKeyPress = LInput
    end
    object BeginnZeit: TEdit
      Left = 128
      Top = 30
      Width = 49
      Height = 21
      TabOrder = 1
      OnExit = DatumChange
      OnKeyDown = MerkeKeyDown
      OnKeyPress = LInput
    end
    object EndeZeit: TEdit
      Left = 128
      Top = 54
      Width = 49
      Height = 21
      TabOrder = 5
      OnExit = DatumChange
      OnKeyDown = MerkeKeyDown
      OnKeyPress = LInput
    end
    object BeginnPersonKuerzelBox: TComboBox
      Left = 228
      Top = 30
      Width = 78
      Height = 21
      AutoCompleteDelay = 2000
      Style = csDropDownList
      DropDownCount = 15
      TabOrder = 3
      OnKeyDown = MerkeKeyDown
    end
    object EndePersonKuerzelBox: TComboBox
      Left = 228
      Top = 54
      Width = 78
      Height = 21
      AutoCompleteDelay = 2000
      Style = csDropDownList
      DropDownCount = 15
      TabOrder = 7
      OnKeyDown = MerkeKeyDown
    end
    object BeginnButton: TButton
      Left = 184
      Top = 31
      Width = 37
      Height = 21
      Caption = 'jetzt'
      TabOrder = 2
      OnClick = BeginnEndeButtonClick
    end
    object EndeButton: TButton
      Left = 184
      Top = 55
      Width = 37
      Height = 21
      Caption = 'jetzt'
      TabOrder = 6
      OnClick = BeginnEndeButtonClick
    end
    object Unterschrift: TComboBox
      Left = 539
      Top = 46
      Width = 257
      Height = 21
      Style = csDropDownList
      TabOrder = 17
      OnKeyDown = MerkeKeyDown
      OnKeyPress = LInput
    end
    object FertigDruck: TButton
      Left = 539
      Top = 6
      Width = 96
      Height = 19
      Hint = 
        '"fertig erfasst" und PB sofort ausdrucken|"fertig erfasst" marki' +
        'eren, Pr'#252'fbericht sofort ausdrucken, Nachfrage'
      Caption = '&fertig+druck'
      TabOrder = 15
      OnClick = PruefberichtSofortdruckClick
    end
    object Button1: TButton
      Left = 502
      Top = 72
      Width = 125
      Height = 25
      Caption = 'Beurteilung hinzuf'#252'gen'
      TabOrder = 14
      OnClick = Beurteilung1Click
    end
    object ErgebnistextNr: TEdit
      Left = 127
      Top = 81
      Width = 35
      Height = 21
      Hint = '|per F8 suchen oder einfach die Nummer eintippen'
      TabOrder = 8
      OnKeyDown = MerkeKeyDown
      OnKeyPress = LInput
    end
    object ErgebnisTextNr2: TEdit
      Left = 163
      Top = 81
      Width = 35
      Height = 21
      Hint = '|per F8 suchen oder einfach die Nummer eintippen'
      TabOrder = 9
      OnKeyDown = MerkeKeyDown
      OnKeyPress = LInput
    end
    object ErgebnisTextNr3: TEdit
      Left = 199
      Top = 81
      Width = 35
      Height = 21
      Hint = '|per F8 suchen oder einfach die Nummer eintippen'
      TabOrder = 10
      OnKeyDown = MerkeKeyDown
      OnKeyPress = LInput
    end
    object ErgebnisTextNr4: TEdit
      Left = 235
      Top = 81
      Width = 35
      Height = 21
      Hint = '|per F8 suchen oder einfach die Nummer eintippen'
      TabOrder = 11
      OnKeyDown = MerkeKeyDown
      OnKeyPress = LInput
    end
    object ErgebnisTextNr5: TEdit
      Left = 271
      Top = 81
      Width = 35
      Height = 21
      Hint = '|per F8 suchen oder einfach die Nummer eintippen'
      TabOrder = 12
      OnKeyDown = MerkeKeyDown
      OnKeyPress = LInput
    end
    object edZusatzInfo01: TJvEdit
      Tag = 1
      Left = 127
      Top = 103
      Width = 35
      Height = 21
      Hint = 'Max -> 9999 '
      MaxLength = 4
      TabOrder = 18
      Text = ''
      NumbersOnly = True
    end
    object edZusatzInfo02: TJvEdit
      Tag = 2
      Left = 163
      Top = 103
      Width = 35
      Height = 21
      Hint = 'Max -> 9999 '
      MaxLength = 4
      TabOrder = 19
      Text = ''
      NumbersOnly = True
    end
    object edZusatzInfo03: TJvEdit
      Tag = 3
      Left = 199
      Top = 103
      Width = 35
      Height = 21
      Hint = 'Max -> 9999 '
      MaxLength = 4
      TabOrder = 20
      Text = ''
      NumbersOnly = True
    end
    object edZusatzInfo04: TJvEdit
      Tag = 4
      Left = 235
      Top = 103
      Width = 35
      Height = 21
      Hint = 'Max -> 9999 '
      MaxLength = 4
      TabOrder = 21
      Text = ''
      NumbersOnly = True
    end
    object edZusatzInfo05: TJvEdit
      Tag = 5
      Left = 271
      Top = 103
      Width = 35
      Height = 21
      Hint = 'Max -> 9999 '
      MaxLength = 4
      TabOrder = 22
      Text = ''
      NumbersOnly = True
    end
    object edWirkstoff: TJvEdit
      Left = 554
      Top = 103
      Width = 139
      Height = 21
      Hint = 'Auswahl mit rechte Maustaste'
      EmptyValue = 'Wirkstoffliste'
      PopupMenu = popWirkstoff
      TabOrder = 13
      Text = ''
      OnExit = edWirkstoffExit
    end
    object btnA_Version: TButton
      Left = 310
      Top = 102
      Width = 166
      Height = 22
      Caption = 'A-Version-Text'
      TabOrder = 23
      Visible = False
      OnClick = btnA_VersionClick
    end
  end
  object Unterauftrag: TCheckBox
    Left = 8
    Top = 428
    Width = 123
    Height = 17
    Hint = '|Unterauftragsvergabe wird als Zusatztext im PB eingeblendet'
    Caption = 'Unterauftragsvergabe'
    PopupMenu = PopupOpen
    TabOrder = 8
    OnClick = UnterauftragClick
    OnKeyDown = MerkeKeyDown
  end
  object PruefberichtNotizButton: TButton
    Left = 343
    Top = 19
    Width = 97
    Height = 21
    Caption = 'Vereinbarungen'
    TabOrder = 1
    OnClick = PruefberichtNotizButtonClick
  end
  object AbschlussButton: TButton
    Left = 448
    Top = 19
    Width = 97
    Height = 21
    Caption = 'PB abschlie'#223'en'
    TabOrder = 2
    OnClick = abschliessen1Click
  end
  object ErfassKuerzel: TEdit
    Left = 194
    Top = 429
    Width = 78
    Height = 21
    Color = clBtnFace
    ReadOnly = True
    TabOrder = 6
  end
  object UAuftragNehmer: TComboBox
    Left = 141
    Top = 405
    Width = 136
    Height = 21
    TabOrder = 7
  end
  object EVersanddatum: TEdit
    Left = 584
    Top = 411
    Width = 73
    Height = 21
    TabOrder = 9
  end
  object ButtonBestGrenzen: TButton
    Left = 707
    Top = 44
    Width = 65
    Height = 22
    Caption = 'Best. Grenz.'
    TabOrder = 13
    OnClick = ButtonBestGrenzenClick
  end
  object cbAltMeth: TCheckBox
    Left = 681
    Top = 71
    Width = 137
    Height = 17
    Alignment = taLeftJustify
    Caption = 'Altern. Meth. freischalten'
    TabOrder = 14
  end
  object PnlPBGenehmigung: TPanel
    Left = 541
    Top = 502
    Width = 277
    Height = 81
    BorderWidth = 1
    BorderStyle = bsSingle
    TabOrder = 17
    object Label11: TLabel
      Left = 22
      Top = 4
      Width = 126
      Height = 13
      Caption = 'Pr'#252'fberichte Genehmigung'
    end
    object Label12: TLabel
      Left = 172
      Top = 4
      Width = 69
      Height = 13
      Caption = 'Personalk'#252'rzel'
    end
    object PBGenehmKuerzelBox: TComboBox
      Left = 168
      Top = 23
      Width = 78
      Height = 21
      AutoCompleteDelay = 2000
      Style = csDropDownList
      DropDownCount = 15
      TabOrder = 0
      OnKeyDown = MerkeKeyDown
    end
    object PBGenehmZeit: TEdit
      Left = 100
      Top = 23
      Width = 49
      Height = 21
      TabOrder = 1
      OnExit = DatumChange
      OnKeyDown = MerkeKeyDown
      OnKeyPress = LInput
    end
    object PBGenehmDatum: TEdit
      Left = 21
      Top = 23
      Width = 73
      Height = 21
      TabOrder = 2
      OnExit = DatumChange
      OnKeyDown = MerkeKeyDown
      OnKeyPress = LInput
    end
    object chkGenehmigt: TJvCheckBox
      Left = 23
      Top = 52
      Width = 72
      Height = 17
      Caption = 'Genehmigt'
      TabOrder = 3
      OnClick = chkGenehmigtClick
      LinkedControls = <>
    end
  end
  object btnBemerkung: TButton
    Left = 258
    Top = 19
    Width = 76
    Height = 21
    Caption = 'Bemerkung'
    TabOrder = 18
    OnClick = btnBemerkungClick
  end
  object chbStandardtext: TCheckBox
    Left = 8
    Top = 407
    Width = 137
    Height = 17
    Caption = 'Standardtext verwenden'
    TabOrder = 19
  end
  object cmbAkk: TJvComboBox
    Left = 118
    Top = 454
    Width = 108
    Height = 21
    TabOrder = 20
    Text = 'siehe Analyse-Art'
    Items.Strings = (
      'siehe Analyse-Art'
      'Akkreditiert'
      'Nicht akkreditiert')
  end
  object PopupOpen: TPopupMenu
    Left = 336
    Top = 224
    object PruefberichtSofortdruck: TMenuItem
      Caption = 'Pr'#252'fbericht sofort drucken'
      OnClick = PruefberichtSofortdruckClick
    end
    object Korrekturseite: TMenuItem
      Caption = 'Korrekturseite anlegen'
      Visible = False
    end
    object PopRuecksetzen: TMenuItem
      Caption = '"fertig erfasst" r'#252'cksetzen'
      OnClick = PopRuecksetzenClick
    end
    object Beurteilung1: TMenuItem
      Caption = 'Beurteilung hinzuf'#252'gen'
      OnClick = Beurteilung1Click
    end
    object abschliessen1: TMenuItem
      Caption = 'PB abschlie'#223'en'
      OnClick = abschliessen1Click
    end
  end
  object popWirkstoff: TJvPopupMenu
    ImageMargin.Left = 0
    ImageMargin.Top = 0
    ImageMargin.Right = 0
    ImageMargin.Bottom = 0
    ImageSize.Height = 0
    ImageSize.Width = 0
    Left = 488
    Top = 168
    object WirkstoffeAutomatischzuordnen1: TMenuItem
      Caption = 'Wirkstoffe Automatisch zuordnen'
      OnClick = WirkstoffeAutomatischzuordnen1Click
    end
    object Wirkstoffeauwhlen1: TMenuItem
      Caption = 'Wirkstoffe auw'#228'hlen '
      OnClick = Wirkstoffeauwhlen1Click
    end
    object Wirkstoffeenternen1: TMenuItem
      Caption = 'Wirkstoffe entfernen'
      OnClick = Wirkstoffeenternen1Click
    end
    object N1: TMenuItem
      Caption = '-'
    end
    object Wirkstoffeansehen1: TMenuItem
      Caption = 'Wirkstoffe ansehen'
      OnClick = Wirkstoffeansehen1Click
    end
  end
end
