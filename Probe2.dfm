object ProbeEin: TProbeEin
  Left = 343
  Top = 497
  BorderIcons = [biSystemMenu, biMinimize, biHelp]
  BorderStyle = bsSingle
  Caption = 'Probeneingang PI-Nummer / Kunde'
  ClientHeight = 619
  ClientWidth = 1295
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = True
  ShowHint = True
  OnActivate = Prov
  OnClose = JobAustragen
  OnCreate = JobEintragen
  OnDestroy = FormDestroy
  OnDeactivate = FormDeactivate
  OnKeyDown = MerkeKeyDown
  OnKeyPress = LInput
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object NameLabel0: TLabel
    Left = 8
    Top = 2
    Width = 398
    Height = 13
    AutoSize = False
    Caption = 'Kunde :'
    PopupMenu = KundePopup
    ShowAccelChar = False
    OnContextPopup = NameLabel0ContextPopup
    OnDblClick = NameLabel0DblClick
  end
  object DatumLabel: TLabel
    Left = 906
    Top = 4
    Width = 40
    Height = 13
    Alignment = taRightJustify
    Caption = 'Datum : '
  end
  object Label2: TLabel
    Left = 8
    Top = 55
    Width = 43
    Height = 13
    Caption = 'Produkt :'
  end
  object Label3: TLabel
    Left = 8
    Top = 79
    Width = 107
    Height = 13
    Caption = 'Probenbezeichnung 1:'
  end
  object Label15: TLabel
    Left = 12
    Top = 557
    Width = 158
    Height = 13
    Caption = 'K'#252'rzel der registrierenden Person:'
  end
  object Label16: TLabel
    Left = 8
    Top = 106
    Width = 107
    Height = 13
    Caption = 'Probenbezeichnung 2:'
  end
  object AbschlussLabel: TLabel
    Left = 842
    Top = 17
    Width = 121
    Height = 13
    Caption = 'Komplett abgeschlossen !'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clRed
    Font.Height = -11
    Font.Name = 'MS Sans Serif'
    Font.Style = []
    ParentFont = False
  end
  object NameLabel1: TLabel
    Left = 8
    Top = 18
    Width = 398
    Height = 13
    AutoSize = False
    Caption = 'Kunde :'
    PopupMenu = KundePopup
    ShowAccelChar = False
    OnContextPopup = NameLabel0ContextPopup
    OnDblClick = NameLabel0DblClick
  end
  object NameLabel2: TLabel
    Left = 8
    Top = 34
    Width = 37
    Height = 13
    Caption = 'Kunde :'
    PopupMenu = KundePopup
    ShowAccelChar = False
    OnContextPopup = NameLabel0ContextPopup
    OnDblClick = NameLabel0DblClick
  end
  object LeftButton: TSpeedButton
    Left = 1106
    Top = 36
    Width = 24
    Height = 24
    Hint = 
      '|speichert diesen Datensatz und w'#228'hlt den vorherigen Datensatz d' +
      'es heutigen Tages an'
    Glyph.Data = {
      66010000424D6601000000000000760000002800000014000000140000000100
      040000000000F000000000000000000000001000000000000000000000000000
      80000080000000808000800000008000800080800000C0C0C000808080000000
      FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00FFFFFFFFFFFF
      FFFFFFFF0000FFFFFFFFFFFFFFFFFFFF0000FFFFFFFFFFFF0FFFFFFF0000FFFF
      FFFFFFF00FFFFFFF0000FFFFFFFFFF070FFFFFFF0000FFFFFFFFF0770FFFFFFF
      0000FFFFFFFF07770FFFFFFF0000FFFFFFF077770FFFFFFF0000FFFFFF077777
      0FFFFFFF0000FFFFF07777770FFFFFFF0000FFFFF07777770FFFFFFF0000FFFF
      FF0777770FFFFFFF0000FFFFFFF077770FFFFFFF0000FFFFFFFF07770FFFFFFF
      0000FFFFFFFFF0770FFFFFFF0000FFFFFFFFFF070FFFFFFF0000FFFFFFFFFFF0
      0FFFFFFF0000FFFFFFFFFFFF0FFFFFFF0000FFFFFFFFFFFFFFFFFFFF0000FFFF
      FFFFFFFFFFFFFFFF0000}
    Spacing = 2
    OnClick = RightButtonClick
  end
  object RightButton: TSpeedButton
    Left = 1144
    Top = 36
    Width = 24
    Height = 24
    Hint = 
      '|speichert diesen Datensatz und w'#228'hlt den n'#228'chsten Datensatz des' +
      ' heutigen Tages an'
    Glyph.Data = {
      66010000424D6601000000000000760000002800000014000000140000000100
      040000000000F000000000000000000000001000000000000000000000000000
      80000080000000808000800000008000800080800000C0C0C000808080000000
      FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00FFFFFFFFFFFF
      FFFFFFFF0000FFFFFFFFFFFFFFFFFFFF0000FFFFFF0FFFFFFFFFFFFF0000FFFF
      FF00FFFFFFFFFFFF0000FFFFFF0F0FFFFFFFFFFF0000FFFFFF0F70FFFFFFFFFF
      0000FFFFFF0F770FFFFFFFFF0000FFFFFF0F7770FFFFFFFF0000FFFFFF0F7777
      0FFFFFFF0000FFFFFF0F777770FFFFFF0000FFFFFF0F777770FFFFFF0000FFFF
      FF0F77770FFFFFFF0000FFFFFF0F7770FFFFFFFF0000FFFFFF0F770FFFFFFFFF
      0000FFFFFF0F70FFFFFFFFFF0000FFFFFF0F0FFFFFFFFFFF0000FFFFFF00FFFF
      FFFFFFFF0000FFFFFF0FFFFFFFFFFFFF0000FFFFFFFFFFFFFFFFFFFF0000FFFF
      FFFFFFFFFFFFFFFF0000}
    Spacing = 2
    OnClick = RightButtonClick
  end
  object StrukturLabel: TLabel
    Left = 272
    Top = 56
    Width = 37
    Height = 13
    Caption = 'Struktur'
    OnDblClick = StrukturLabelDblClick
  end
  object lblTatManuell: TLabel
    Left = 738
    Top = 356
    Width = 3
    Height = 13
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'MS Sans Serif'
    Font.Style = []
    ParentFont = False
  end
  object lblKeinPBDruck: TLabel
    Left = 619
    Top = 4
    Width = 209
    Height = 13
    Caption = '** Der Kunde ben'#246'tig keinen gedruckten PB'
    Color = clRed
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clRed
    Font.Height = -11
    Font.Name = 'MS Sans Serif'
    Font.Style = []
    ParentColor = False
    ParentFont = False
    Visible = False
  end
  object Label18: TLabel
    Left = 8
    Top = 132
    Width = 107
    Height = 13
    Caption = 'Probenbezeichnung 3:'
  end
  object StatusZeile: TStatusBar
    Left = 0
    Top = 600
    Width = 1295
    Height = 19
    Panels = <
      item
        Width = 40
      end
      item
        Width = 490
      end
      item
        Width = 50
      end>
    SizeGrip = False
  end
  object OkButton: TButton
    Left = 989
    Top = 553
    Width = 75
    Height = 25
    Hint = 
      'speichern und verlassen|Datensatz abspeichern und Eingabe verlas' +
      'sen'
    Caption = 'OK'
    TabOrder = 11
    OnClick = Fertig
    OnKeyDown = MerkeKeyDown
    OnKeyPress = LInput
  end
  object ErrButton: TButton
    Left = 1072
    Top = 553
    Width = 75
    Height = 25
    Hint = 'nicht speichern|Datensatz nicht speichern, '#196'nderungen verwerfen'
    Caption = 'Abbrechen'
    TabOrder = 12
    OnClick = Abbruch
    OnKeyDown = MerkeKeyDown
    OnKeyPress = LInput
  end
  object SaveButton: TButton
    Left = 804
    Top = 629
    Width = 75
    Height = 25
    Hint = 'zwischenspeichern|Datensatz zwischendurch abspeichern'
    Caption = #220'bernehmen'
    TabOrder = 13
    OnClick = SaveButtonClick
    OnKeyDown = MerkeKeyDown
    OnKeyPress = LInput
  end
  object Produkt: TEdit
    Left = 120
    Top = 52
    Width = 137
    Height = 21
    TabOrder = 1
    OnKeyDown = MerkeKeyDown
    OnKeyPress = LInput
  end
  object Charge1: TEdit
    Left = 120
    Top = 79
    Width = 528
    Height = 21
    Hint = '|wie vom Auftraggeber angegeben'
    MaxLength = 75
    TabOrder = 2
    OnChange = Charge1Change
    OnEnter = Charge1Enter
    OnExit = Charge1Change
    OnKeyDown = MerkeKeyDown
    OnKeyPress = LInput
  end
  object WeitereProbeButton: TButton
    Left = 1136
    Top = 339
    Width = 90
    Height = 25
    Hint = 
      'erstellt eine Kopie|diese Daten als weiteren Probeneingang kopie' +
      'ren'
    Caption = 'weitere Probe'
    TabOrder = 7
    OnClick = PaabschließenClick
    OnKeyDown = MerkeKeyDown
  end
  object PruefDatenButton: TButton
    Left = 1136
    Top = 503
    Width = 90
    Height = 25
    Hint = 
      'zur Pr'#252'fdaten-Erfassung|Erfassung der Pr'#252'fdaten je Analyseauftra' +
      'g'
    Caption = '--> Pr'#252'fdaten'
    TabOrder = 10
    OnClick = ErgebnisEingabeButtonClick
    OnKeyDown = MerkeKeyDown
  end
  object PiProbenbegleitschein1: TButton
    Left = 1094
    Top = 66
    Width = 115
    Height = 25
    Hint = '|druckt den Probenbegleitschein'
    Caption = 'Probenbegleitschein'
    TabOrder = 5
    OnClick = PiProbenbegleitschein1Click
    OnKeyDown = MerkeKeyDown
  end
  object Charge2: TEdit
    Left = 120
    Top = 103
    Width = 528
    Height = 21
    MaxLength = 75
    TabOrder = 3
    OnChange = Charge1Change
    OnEnter = Charge1Enter
    OnKeyDown = MerkeKeyDown
    OnKeyPress = LInput
  end
  object PiPruefauftragButton: TButton
    Left = 1094
    Top = 98
    Width = 115
    Height = 25
    Hint = 
      '|druckt einen Pr'#252'fauftrag als Anhang zur Rechnung f'#252'r alle Probe' +
      'n dieses Tages'
    Caption = 'Pr'#252'fauftrag drucken'
    TabOrder = 6
    OnClick = PiProbenPruefauftragButtonClick
    OnKeyDown = MerkeKeyDown
  end
  object WeitereSerieButton: TButton
    Left = 1136
    Top = 368
    Width = 90
    Height = 27
    Hint = 
      'erstellt eine Kopie|diese Daten als weiteren Probeneingang mit A' +
      'nalysearten kopieren'
    Caption = 'weitere Serie'
    TabOrder = 9
    OnClick = PaabschließenClick
    OnKeyDown = MerkeKeyDown
  end
  object ErfassKuerzel: TEdit
    Left = 188
    Top = 554
    Width = 73
    Height = 21
    Color = clBtnFace
    ReadOnly = True
    TabOrder = 8
  end
  object PAabschlAB: TButton
    Left = 1136
    Top = 400
    Width = 90
    Height = 27
    Hint = 'PA Abschlie'#223'en und Auftragsbest'#228'tigung versenden'
    Caption = 'PA abschl. / AB'
    TabOrder = 14
    OnClick = PANummerabschliessen1Click
    OnKeyDown = MerkeKeyDown
  end
  object PageControl1: TPageControl
    Left = 9
    Top = 159
    Width = 1121
    Height = 388
    ActivePage = TabBemerkung
    TabOrder = 15
    OnChange = PageControl1Change
    object TabEingang: TTabSheet
      Caption = 'Eingangsdaten'
      ImageIndex = 1
      object Label5: TLabel
        Left = 8
        Top = 11
        Width = 62
        Height = 13
        Caption = 'Eingang am :'
      end
      object Label6: TLabel
        Left = 192
        Top = 11
        Width = 15
        Height = 13
        Caption = 'per'
      end
      object Label7: TLabel
        Left = 8
        Top = 59
        Width = 64
        Height = 13
        Caption = 'Verpackung :'
      end
      object Label8: TLabel
        Left = 8
        Top = 83
        Width = 82
        Height = 13
        Caption = 'Anzahl / Menge :'
      end
      object Label9: TLabel
        Left = 8
        Top = 107
        Width = 103
        Height = 13
        Caption = 'Verschlusssicherung :'
      end
      object Label1: TLabel
        Left = 8
        Top = 171
        Width = 53
        Height = 13
        Caption = 'Lagerraum:'
      end
      object LagerInfo1: TLabel
        Left = 112
        Top = 193
        Width = 56
        Height = 13
        Caption = 'Lagerinfo1 :'
      end
      object Label13: TLabel
        Left = 8
        Top = 143
        Width = 66
        Height = 13
        Caption = 'Sichtpr'#252'fung :'
      end
      object Label11: TLabel
        Left = 368
        Top = 126
        Width = 99
        Height = 13
        Caption = 'Probennahme durch:'
      end
      object Label30: TLabel
        Left = 8
        Top = 35
        Width = 72
        Height = 13
        Caption = 'Herkunftsland :'
      end
      object Label28: TLabel
        Left = 368
        Top = 171
        Width = 100
        Height = 13
        Caption = 'Eingangstemperatur :'
      end
      object Label24: TLabel
        Left = 368
        Top = 41
        Width = 100
        Height = 13
        Caption = 'Versender der Probe:'
      end
      object Label25: TLabel
        Left = 368
        Top = 59
        Width = 28
        Height = 13
        Caption = 'Firma:'
      end
      object Label26: TLabel
        Left = 368
        Top = 83
        Width = 27
        Height = 13
        Caption = 'Land:'
      end
      object Label19: TLabel
        Left = 368
        Top = 11
        Width = 38
        Height = 13
        Caption = 'Termin :'
      end
      object Label10: TLabel
        Left = 488
        Top = 11
        Width = 39
        Height = 13
        Caption = 'Uhrzeit :'
      end
      object LagerInfo2: TLabel
        Left = 112
        Top = 209
        Width = 56
        Height = 13
        Caption = 'Lagerinfo2 :'
      end
      object Label12: TLabel
        Left = 368
        Top = 107
        Width = 44
        Height = 13
        Caption = 'Siegelnr.:'
      end
      object Label17: TLabel
        Left = 367
        Top = 197
        Width = 97
        Height = 13
        Caption = 'Verl. Probenlagerzeit'
      end
      object EingangAm: TEdit
        Left = 112
        Top = 8
        Width = 73
        Height = 21
        TabOrder = 0
        OnExit = EingangAmExit
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object EingangPer: TComboBox
        Left = 216
        Top = 8
        Width = 129
        Height = 21
        Style = csDropDownList
        TabOrder = 1
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Verpackung: TComboBox
        Left = 112
        Top = 56
        Width = 233
        Height = 21
        Style = csDropDownList
        TabOrder = 5
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Anzahl: TEdit
        Left = 112
        Top = 80
        Width = 233
        Height = 21
        MaxLength = 30
        TabOrder = 6
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Sichtpruefung: TEdit
        Left = 112
        Top = 140
        Width = 233
        Height = 21
        MaxLength = 30
        TabOrder = 11
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Probenentnahme: TEdit
        Left = 368
        Top = 140
        Width = 201
        Height = 21
        MaxLength = 30
        TabOrder = 12
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Vereinbarungen1: TButton
        Left = 16
        Top = 232
        Width = 97
        Height = 33
        Caption = 'Vereinbarungen'
        TabOrder = 15
        OnClick = Vereinbarungen1Click
      end
      object Sicherung: TComboBox
        Left = 112
        Top = 104
        Width = 233
        Height = 21
        Style = csDropDownList
        MaxLength = 30
        TabOrder = 7
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Herkunftsland: TComboBox
        Left = 112
        Top = 32
        Width = 233
        Height = 21
        TabOrder = 4
        OnExit = HerkunftslandExit
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Lagerraum: TComboBox
        Left = 112
        Top = 168
        Width = 233
        Height = 21
        Style = csDropDownList
        MaxLength = 30
        TabOrder = 13
        OnChange = LagerraumChange
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Temperatur: TEdit
        Left = 504
        Top = 167
        Width = 65
        Height = 21
        MaxLength = 5
        TabOrder = 14
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object IntFirma: TEdit
        Left = 400
        Top = 56
        Width = 169
        Height = 21
        TabOrder = 8
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object IntLand: TComboBox
        Left = 400
        Top = 80
        Width = 169
        Height = 21
        Style = csDropDownList
        TabOrder = 9
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object IntTerminDatum: TEdit
        Left = 409
        Top = 8
        Width = 73
        Height = 21
        TabOrder = 2
        OnExit = IntTerminDatumExit
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object IntTerminZeit: TEdit
        Left = 528
        Top = 8
        Width = 41
        Height = 21
        TabOrder = 3
        OnExit = IntTerminDatumExit
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Siegelnummer: TEdit
        Left = 418
        Top = 104
        Width = 151
        Height = 21
        MaxLength = 20
        TabOrder = 10
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object ProbLagerZeit: TEdit
        Left = 504
        Top = 194
        Width = 65
        Height = 21
        MaxLength = 5
        TabOrder = 16
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
    end
    object TabNachuntersuchung: TTabSheet
      Caption = 'Nachuntersuchung'
      ImageIndex = 3
      object Label4: TLabel
        Left = 11
        Top = 10
        Width = 381
        Height = 13
        Caption = 
          'Nachuntersuchungen eintragen und einen Verweis in der Analysenli' +
          'ste herstellen'
      end
      object Vereinbarungen2: TButton
        Left = 480
        Top = 6
        Width = 97
        Height = 25
        Caption = 'Vereinbarungen'
        TabOrder = 1
        OnClick = Vereinbarungen1Click
      end
      object NuGrid: TStringGrid
        Left = 3
        Top = 37
        Width = 561
        Height = 225
        ColCount = 7
        DefaultRowHeight = 19
        RowCount = 11
        Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRowSelect, goThumbTracking]
        ScrollBars = ssVertical
        TabOrder = 0
        OnDblClick = NuGridDblClick
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
    end
    object TabWennDann: TTabSheet
      Caption = 'Wenn-Dann'
      ImageIndex = 6
      object Label21: TLabel
        Left = 11
        Top = 2
        Width = 291
        Height = 13
        Caption = 'Wenn / Dann - Tabelle: falls noch ok, dann pr'#252'fe weiter auf...'
      end
      object WdAktivierenButton: TButton
        Left = 8
        Top = 243
        Width = 153
        Height = 21
        Caption = 'n'#228'chsten Punkt aktivieren'
        TabOrder = 1
        OnClick = WdAktivierenButtonClick
      end
      object WdGrid: TStringGrid
        Left = 3
        Top = 21
        Width = 561
        Height = 208
        ColCount = 7
        DefaultRowHeight = 19
        RowCount = 21
        Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goDrawFocusSelected, goEditing, goTabs, goThumbTracking]
        ScrollBars = ssVertical
        TabOrder = 0
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
        OnSelectCell = WdGridSelectCell
      end
    end
    object TabBemerkung: TTabSheet
      Caption = 'Bemerkung'
      ImageIndex = 2
      object Label14: TLabel
        Left = 8
        Top = 8
        Width = 276
        Height = 13
        Caption = 'Bemerkung auf Probenbegleitschein fur Labor+PB-Wesen:'
      end
      object Label29: TLabel
        Left = 8
        Top = 262
        Width = 471
        Height = 13
        Caption = 
          'Grund der '#196'nderung/'#214'ffnung einer Probe (eines Pr'#252'fberichtes) eve' +
          'ntuell mit Abk'#252'rzungen angeben:'
      end
      object Label27: TLabel
        Left = 8
        Top = 112
        Width = 136
        Height = 13
        Caption = 'Hinweis auf dem Pr'#252'fauftrag:'
      end
      object InfoMemo: TMemo
        Left = 8
        Top = 24
        Width = 468
        Height = 81
        MaxLength = 200
        TabOrder = 0
        OnKeyDown = MerkeKeyDown
      end
      object IntAenderGrund: TEdit
        Left = 8
        Top = 276
        Width = 468
        Height = 21
        Hint = '|Grund der '#196'nderung angeben: weshalb hat PB ein "A" als Zusatz ?'
        MaxLength = 100
        TabOrder = 1
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object PaBemerkung: TMemo
        Left = 8
        Top = 128
        Width = 468
        Height = 121
        MaxLength = 200
        TabOrder = 2
        OnKeyDown = MerkeKeyDown
      end
      object pnPA: TJvPanel
        AlignWithMargins = True
        Left = 496
        Top = 0
        Width = 617
        Height = 360
        Margins.Left = 0
        Margins.Top = 0
        Margins.Right = 0
        Margins.Bottom = 0
        Align = alRight
        BevelOuter = bvNone
        TabOrder = 3
        object GroupBox3: TGroupBox
          AlignWithMargins = True
          Left = 3
          Top = 3
          Width = 604
          Height = 347
          Margins.Right = 10
          Margins.Bottom = 10
          Align = alClient
          Caption = 'PA-Bemerkung'
          TabOrder = 0
          object pnPA_Laft: TJvPanel
            AlignWithMargins = True
            Left = 12
            Top = 25
            Width = 106
            Height = 280
            Margins.Left = 10
            Margins.Top = 10
            Margins.Right = 0
            Margins.Bottom = 10
            Align = alLeft
            BevelOuter = bvNone
            TabOrder = 0
            object grdPA: TJvDBUltimGrid
              Left = 0
              Top = 0
              Width = 106
              Height = 280
              Align = alClient
              BorderStyle = bsNone
              DataSource = srcPA
              Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgAlwaysShowSelection, dgConfirmDelete, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
              TabOrder = 0
              TitleFont.Charset = DEFAULT_CHARSET
              TitleFont.Color = clWindowText
              TitleFont.Height = -11
              TitleFont.Name = 'MS Sans Serif'
              TitleFont.Style = []
              OnExit = grdPAExit
              BevelInner = bvNone
              SelectColumnsDialogStrings.Caption = 'Select columns'
              SelectColumnsDialogStrings.OK = '&OK'
              SelectColumnsDialogStrings.NoSelectionWarning = 'At least one column must be visible!'
              CanDelete = False
              EditControls = <>
              RowsHeight = 17
              TitleRowHeight = 17
              Columns = <
                item
                  Expanded = False
                  FieldName = 'PA'
                  ReadOnly = True
                  Visible = True
                end>
            end
          end
          object pnPA_Bottom: TJvPanel
            AlignWithMargins = True
            Left = 2
            Top = 315
            Width = 600
            Height = 30
            Margins.Left = 0
            Margins.Top = 0
            Margins.Right = 0
            Margins.Bottom = 0
            Align = alBottom
            BevelOuter = bvNone
            TabOrder = 1
            Visible = False
            object btnBemerkungUebernehmen: TButton
              AlignWithMargins = True
              Left = 3
              Top = 3
              Width = 594
              Height = 24
              Align = alClient
              Caption = 'btnBemerkungUebernehmen'
              TabOrder = 0
              OnClick = btnBemerkungUebernehmenClick
            end
          end
          object pnPA_AllClient: TJvPanel
            AlignWithMargins = True
            Left = 118
            Top = 15
            Width = 484
            Height = 300
            Margins.Left = 0
            Margins.Top = 0
            Margins.Right = 0
            Margins.Bottom = 0
            Align = alClient
            BevelOuter = bvNone
            TabOrder = 2
            ExplicitLeft = 394
            ExplicitTop = 223
            ExplicitWidth = 600
            ExplicitHeight = 185
            object lblPA_Text: TLabel
              AlignWithMargins = True
              Left = 10
              Top = 0
              Width = 474
              Height = 20
              Margins.Left = 10
              Margins.Top = 0
              Margins.Right = 0
              Margins.Bottom = 0
              Align = alTop
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -16
              Font.Name = 'MS Sans Serif'
              Font.Style = [fsBold]
              ParentFont = False
              ExplicitWidth = 6
            end
            object DBMemo1: TDBMemo
              AlignWithMargins = True
              Left = 10
              Top = 30
              Width = 464
              Height = 260
              Margins.Left = 10
              Margins.Top = 10
              Margins.Right = 10
              Margins.Bottom = 10
              Align = alClient
              BevelInner = bvNone
              BorderStyle = bsNone
              Color = clCream
              DataField = 'Text'
              DataSource = srcPA
              MaxLength = 200
              TabOrder = 0
              OnExit = grdPAExit
              ExplicitLeft = 128
              ExplicitTop = 25
              ExplicitHeight = 280
            end
          end
        end
      end
    end
    object TabErgebnis: TTabSheet
      Caption = 'Ergebnisse'
      ImageIndex = 4
      object ErgLabel: TLabel
        Left = 661
        Top = 255
        Width = 41
        Height = 13
        Alignment = taRightJustify
        Caption = 'Ergebnis'
      end
      object PbDruckButton: TButton
        Left = 122
        Top = 309
        Width = 73
        Height = 25
        Hint = '|druckt den / die selektierten Pr'#252'fberichte aus'
        Caption = 'PB &drucken'
        TabOrder = 1
        OnClick = PbDruckButtonClick
        OnKeyDown = MerkeKeyDown
      end
      object PdfDruckButton: TButton
        Left = 201
        Top = 309
        Width = 81
        Height = 25
        Hint = '|erstellt aus den selektierten Pr'#252'fberichten eine PDF-Datei'
        Caption = 'PD&F erstellen'
        TabOrder = 2
        OnClick = PbDruckButtonClick
        OnKeyDown = MerkeKeyDown
      end
      object ErgebnisEingabeButton: TButton
        Left = 11
        Top = 309
        Width = 105
        Height = 25
        Hint = '|zur selektierten Zeile wird die Ergebniseingabe ge'#246'ffnet'
        Caption = '&Ergebnis eingeben'
        TabOrder = 0
        OnClick = ErgebnisEingabeButtonClick
        OnKeyDown = MerkeKeyDown
      end
      object NeuPanrButton: TButton
        Left = 367
        Top = 309
        Width = 74
        Height = 25
        Hint = '|vergibt f'#252'r eine Nachuntersuchung eine neue PA-Nummer.'
        Caption = '&neue PA-Nr.'
        TabOrder = 4
        OnClick = NeuPanrButtonClick
        OnKeyDown = MerkeKeyDown
      end
      object AlleButton: TButton
        Left = 665
        Top = 280
        Width = 33
        Height = 17
        Caption = 'alle'
        TabOrder = 5
        OnClick = AlleButtonClick
      end
      object PbPdfDruckButton: TButton
        Left = 288
        Top = 309
        Width = 73
        Height = 25
        Hint = '|erstellt aus den selektierten Pr'#252'fberichten eine PDF-Datei'
        Caption = 'PB-PDF'
        TabOrder = 3
        OnClick = PbDruckButtonClick
        OnKeyDown = MerkeKeyDown
      end
      object btneMail: TButton
        Left = 11
        Top = 274
        Width = 73
        Height = 25
        Hint = '|vergibt f'#252'r eine Nachuntersuchung eine neue PA-Nummer.'
        Caption = 'e&Mail'
        Enabled = False
        TabOrder = 6
        Visible = False
        OnClick = btneMailClick
        OnKeyDown = MerkeKeyDown
      end
      object SBErzeugenButton: TButton
        Left = 419
        Top = 273
        Width = 75
        Height = 25
        Caption = 'SB erzeugen'
        TabOrder = 7
        OnClick = SBErzeugenButtonClick
      end
      object SBDruckenButton: TButton
        Left = 500
        Top = 273
        Width = 75
        Height = 25
        Caption = 'SB Drucken'
        TabOrder = 8
        OnClick = SBDruckenButtonClick
      end
      object SBPDFButton: TButton
        Left = 581
        Top = 273
        Width = 75
        Height = 25
        Caption = 'SB PDF'
        TabOrder = 9
        OnClick = SBDruckenButtonClick
      end
      object SBBeurteilungButton: TButton
        Left = 500
        Top = 304
        Width = 75
        Height = 25
        Caption = 'SB Beurteilung'
        TabOrder = 10
        OnClick = SBBeurteilungButtonClick
      end
      object GroupBox1: TGroupBox
        Left = 97
        Top = 260
        Width = 218
        Height = 43
        Caption = 'Pr'#252'fberichtssprache'
        TabOrder = 11
        OnExit = GroupBox1Exit
        object chbSprachePB: TCheckListBox
          Left = 9
          Top = 19
          Width = 134
          Height = 16
          BevelInner = bvNone
          BevelOuter = bvNone
          BorderStyle = bsNone
          Columns = 2
          ItemHeight = 13
          Items.Strings = (
            'Deutsch'
            'Englisch')
          TabOrder = 0
          OnClick = chbSprachePBClick
        end
        object btnWieKunde: TButton
          Left = 144
          Top = 13
          Width = 65
          Height = 25
          Caption = 'wie Kunde'
          TabOrder = 1
          OnClick = btnWieKundeClick
        end
      end
      object ErgebnisGrid: TStringGrid
        Left = 0
        Top = 0
        Width = 1113
        Height = 255
        Align = alTop
        ColCount = 6
        DefaultColWidth = 30
        DefaultRowHeight = 18
        RowCount = 25
        Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRangeSelect, goDrawFocusSelected, goRowSelect, goThumbTracking]
        PopupMenu = ErgebnisPopup
        TabOrder = 12
        OnClick = ErgebnisGridClick
        OnContextPopup = ErgebnisGridContextPopup
        OnDblClick = ErgebnisEingabeButtonClick
        OnDrawCell = ErgebnisGridDrawCell
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
        OnMouseMove = ErgebnisGridMouseMove
        OnSelectCell = ErgebnisGridSelectCell
        ColWidths = (
          30
          30
          30
          30
          30
          37)
      end
    end
  end
  object pnlPGS: TPanel
    Left = 1215
    Top = 76
    Width = 12
    Height = 9
    BevelOuter = bvLowered
    ParentBackground = False
    TabOrder = 16
  end
  object pnlPA: TPanel
    Left = 1215
    Top = 105
    Width = 12
    Height = 9
    BevelOuter = bvLowered
    ParentBackground = False
    TabOrder = 17
  end
  object btnPGSfPA: TButton
    Left = 933
    Top = 67
    Width = 155
    Height = 25
    Hint = '|druckt die Probenbegleitscheine f'#252'r einen PA'
    Caption = 'Probenbegleitscheine f'#252'r PA'
    TabOrder = 18
    OnClick = AlleProbenbegleitscheineeinesPA1Click
    OnKeyDown = MerkeKeyDown
  end
  object cbOnHold: TCheckBox
    Left = 617
    Top = 29
    Width = 164
    Height = 17
    Caption = 'Probe wartet auf Informationen'
    TabOrder = 19
  end
  object cbNachmuster: TCheckBox
    Left = 617
    Top = 52
    Width = 134
    Height = 17
    Caption = 'Nachmuster angefordert'
    TabOrder = 20
  end
  object btnBemerkung: TButton
    Left = 933
    Top = 97
    Width = 155
    Height = 25
    Caption = 'Bemerkung PB-Wesen'
    TabOrder = 21
    OnClick = btnBemerkungClick
  end
  object btnMibiProbenbegl: TButton
    Left = 1136
    Top = 447
    Width = 90
    Height = 25
    Caption = 'Mibi Probenbegl'
    TabOrder = 22
    Visible = False
    OnClick = btnMibiProbenbeglClick
  end
  object cbTatManuell: TCheckBox
    Left = 1144
    Top = 428
    Width = 100
    Height = 17
    Caption = 'TAT manuell'
    TabOrder = 23
    OnClick = cbTatManuellClick
  end
  object MibiRefDatum: TEdit
    Left = 1136
    Top = 471
    Width = 90
    Height = 21
    Hint = 'Ref.Datum f'#252'r Analyseanfang'
    Alignment = taCenter
    TabOrder = 24
    Visible = False
    OnExit = MibiRefDatumExit
    OnKeyDown = MerkeKeyDown
    OnKeyPress = LInput
  end
  object btnCSM: TButton
    Left = 933
    Top = 37
    Width = 155
    Height = 25
    Caption = 'CSM-Daten'
    TabOrder = 25
    OnClick = btnCSMClick
  end
  object Button1: TButton
    Left = 1153
    Top = 553
    Width = 75
    Height = 25
    Caption = #220'bernehmen'
    TabOrder = 26
    OnClick = SaveButtonClick
  end
  object GroupBox2: TGroupBox
    Left = 1136
    Top = 159
    Width = 156
    Height = 150
    Caption = 'Label drucken'
    TabOrder = 27
    object Label20: TLabel
      Left = 7
      Top = 104
      Width = 40
      Height = 13
      Caption = 'Barcode'
    end
    object EtikettDruckenButton: TButton
      Left = 6
      Top = 73
      Width = 90
      Height = 25
      Hint = '|'#252'ber Labelprinter pro markierte Zeile ein Etikett drucken'
      Caption = '&Netzwerk'
      TabOrder = 0
      OnClick = EtikettDruckenButtonClick
    end
    object pnlLabel: TPanel
      Left = 44
      Top = 26
      Width = 12
      Height = 9
      BevelOuter = bvLowered
      ParentBackground = False
      TabOrder = 1
    end
    object TxtNrLabelDruck: TEdit
      Left = 7
      Top = 20
      Width = 22
      Height = 21
      Hint = '|Anzahl Label zu drucken. Max. 30'
      Alignment = taCenter
      MaxLength = 2
      NumbersOnly = True
      TabOrder = 2
      Text = '1'
      TextHint = 'Anzahl Label'
    end
    object btnEtikettLokal: TButton
      Left = 6
      Top = 47
      Width = 90
      Height = 25
      Hint = '|'#252'ber Labelprinter pro markierte Zeile ein Etikett drucken'
      Caption = '&Mein Drucker'
      TabOrder = 3
      OnClick = btnEtikettLokalClick
    end
  end
  object Charge3: TEdit
    Left = 120
    Top = 127
    Width = 528
    Height = 21
    MaxLength = 75
    TabOrder = 4
    OnChange = Charge1Change
    OnEnter = Charge1Enter
  end
  object chbAutoXML1: TCheckBox
    Left = 412
    Top = 2
    Width = 74
    Height = 17
    Caption = 'XML '
    TabOrder = 28
  end
  object chbAutoXML2: TCheckBox
    Left = 412
    Top = 18
    Width = 74
    Height = 17
    Caption = 'XML'
    TabOrder = 29
  end
  object chbAutoXML3: TCheckBox
    Left = 412
    Top = 34
    Width = 74
    Height = 17
    Caption = 'XML'
    TabOrder = 30
  end
  object cmbBarCode: TJvComboBox
    Left = 1143
    Top = 277
    Width = 143
    Height = 21
    TabOrder = 31
    OnExit = cmbBarCodeExit
  end
  object ErgebnisPopup: TPopupMenu
    OnPopup = ErgebnisPopupPopup
    Left = 284
    Top = 549
    object Ergebniseingeben1: TMenuItem
      Caption = 'Ergebnis eingeben'
      OnClick = ErgebnisEingabeButtonClick
    end
    object mehrereAnalysenhinzufgen1: TMenuItem
      Caption = 'mehrere Analysen hinzuf'#252'gen'
      OnClick = mehrereAnalysenhinzufgen1Click
    end
    object AnalyseHinzu1: TMenuItem
      Caption = 'eine Analyse hinzuf'#252'gen'
      OnClick = AnalyseHinzuClick
    end
    object AnalyseWeg1: TMenuItem
      Caption = 'Analyse entfernen'
      OnClick = AnalyseWeg1Click
    end
    object Korrekturseiteanlegen1: TMenuItem
      Caption = 'Korrekturseite anlegen'
      OnClick = Korrekturseiteanlegen1Click
    end
    object PANummerndern1: TMenuItem
      Caption = 'PA-Nummer '#228'ndern'
      OnClick = PANummerndern1Click
    end
    object PANummerabschlieen1: TMenuItem
      Caption = 'PA-Nummer abschlie'#223'en'
      OnClick = PANummerabschliessen1Click
    end
    object KundenAuftragNummer1: TMenuItem
      Caption = 'Kunden-Auftrag-Nummer'
      object KuAuftragNrndern1: TMenuItem
        Caption = 'Kunden-Auftrag-Nr '#228'ndern'
        OnClick = KuAuftragNrndern1Click
      end
      object dieseKuAuftrNrkopieren1: TMenuItem
        Caption = 'diese Ku-Auftr.Nr kopieren'
        OnClick = dieseKuAuftrNrkopieren1Click
      end
    end
    object Kundezuordnen1: TMenuItem
      Caption = 'Kunde zuordnen'
      OnClick = Kundezuordnen1Click
    end
    object AlleProbenbegleitscheineeinesPA1: TMenuItem
      Caption = 'Alle Probenbegleitscheine eines PA'
      OnClick = AlleProbenbegleitscheineeinesPA1Click
    end
    object Nachuntersuchungzuordnen1: TMenuItem
      Caption = 'Nachuntersuchung zuordnen'
      OnClick = Nachuntersuchungzuordnen1Click
    end
    object WennDannEintragNr1: TMenuItem
      Caption = 'Wenn / Dann - Eintrag-Nr'
      OnClick = WennDannEintragNr1Click
    end
    object Termindatumsetzen1: TMenuItem
      Caption = 'Termindatum setzen'
      OnClick = Termindatumsetzen1Click
    end
    object weitereAenderungen1: TMenuItem
      Caption = 'weitere '#196'nderungen'
      ShortCut = 113
      OnClick = weitereAenderungen1Click
    end
    object SchwermetalleEintragen1: TMenuItem
      Caption = 'Feste Parameter nachtragen'
      OnClick = SchwermetalleEintragen1Click
    end
    object PBdrucken1: TMenuItem
      Caption = 'PB drucken'
      OnClick = PbDruckButtonClick
    end
    object PBaufanderenKundendrucken1: TMenuItem
      Caption = 'PB auf anderen Kunden drucken'
      OnClick = PBaufanderenKundendrucken1Click
    end
    object PBNummeraufNullsetzen1: TMenuItem
      Caption = 'PB-Nummer auf Null setzen'
      OnClick = PBNummeraufNullsetzen1Click
    end
    object Auftragsbestaetigung: TMenuItem
      Caption = 'Auftragsbest'#228'tigung drucken'
      OnClick = AuftragsbestaetigungClick
    end
    object AuftragsbestaetigungPDF: TMenuItem
      Caption = 'Auftragsbest'#228'tigung als PDF'
      OnClick = AuftragsbestaetigungClick
    end
    object Auftragbesttigungaltdrucken1: TMenuItem
      Caption = 'Auftragsbest'#228'tigung (alt) drucken'
      Enabled = False
      Visible = False
      OnClick = AuftragsbestaetigungClick_Alt
    end
    object AuftragsbesttigungaltalsPDF1: TMenuItem
      Caption = 'Auftragsbest'#228'tigung (alt) als PDF'
      Enabled = False
      Visible = False
      OnClick = AuftragsbestaetigungClick_Alt
    end
    object Abschliessen1: TMenuItem
      Caption = 'abschlie'#223'en'
      OnClick = Abschliessen1Click
    end
    object Infoanzeigen1: TMenuItem
      Caption = 'Info anzeigen'
      OnClick = Infoanzeigen1Click
    end
    object Aktualisieren1: TMenuItem
      Caption = 'Aktualisieren'
      ShortCut = 116
      OnClick = Aktualisieren1Click
    end
    object Zusatz1XMLKunde: TMenuItem
      Caption = 'Zus'#228'tzich PB an Kunde...'
      OnClick = ZusatzPBKundeClick
    end
    object mnPollenanalyse: TMenuItem
      Caption = 'Pollenanalyse'
      object mnPollenanalysesetzen: TMenuItem
        Caption = 'Pollenanalyse setzen'
        OnClick = Pollenanalysesetzen1Click
      end
      object Pollenanalyseansehen2: TMenuItem
        Caption = 'Pollenanalyse ansehen'
        OnClick = Pollenanalyseansehen1Click
      end
      object PollenanalysenPruefen: TMenuItem
        Caption = 'Pollenanalysen pr'#252'fen'
        OnClick = PollenanalysenPruefenClick
      end
    end
    object mnKorrektur: TMenuItem
      Caption = 'Korrektur'
      OnClick = mnKorrekturClick
    end
  end
  object KundePopup: TPopupMenu
    Left = 372
    Top = 549
    object KundeAendern1: TMenuItem
      Caption = 'Kunde '#228'ndern'
      OnClick = KundeAendern1Click
    end
    object Kundenstammdaten1: TMenuItem
      Caption = 'Kundenstammdaten'
      OnClick = Kundenstammdaten1Click
    end
    object KundenAuftragsnummer1: TMenuItem
      Caption = 'Kunden-Auftragsnummer'
      OnClick = KundenAuftragsnummer1Click
    end
  end
  object frxReport1: TfrxReport
    Version = '4.12.2'
    DataSet = frxDBDataset1
    DataSetName = 'frxDBDataset1'
    DotMatrixReport = False
    IniFile = '\Software\Fast Reports'
    PreviewOptions.Buttons = [pbPrint, pbLoad, pbSave, pbExport, pbZoom, pbFind, pbOutline, pbPageSetup, pbTools, pbEdit, pbNavigator, pbExportQuick]
    PreviewOptions.Zoom = 1.000000000000000000
    PrintOptions.Printer = 'Default'
    PrintOptions.PrintOnSheet = 0
    PrintOptions.ShowDialog = False
    ReportOptions.CreateDate = 43789.418143321800000000
    ReportOptions.LastChange = 45468.581074270840000000
    ScriptLanguage = 'PascalScript'
    ScriptText.Strings = (
      'begin'
      ''
      'end.')
    Left = 959
    Top = 384
    Datasets = <
      item
        DataSet = frxDBDataset1
        DataSetName = 'frxDBDataset1'
      end>
    Variables = <>
    Style = <>
    object Data: TfrxDataPage
      Height = 1000.000000000000000000
      Width = 1000.000000000000000000
    end
    object Page1: TfrxReportPage
      PaperWidth = 42.000000000000000000
      PaperHeight = 18.000000000000000000
      PaperSize = 256
      object BarCode4: TfrxBarCodeView
        Align = baCenter
        Left = 5.770130000000009000
        Top = 1.779530000000000000
        Width = 147.200000000000000000
        Height = 26.456666060000000000
        ShowHint = False
        BarType = bcCode_2_5_interleaved
        DataField = 'Barcode'
        DataSet = frxDBDataset1
        DataSetName = 'frxDBDataset1'
        Expression = '123456'
        Rotation = 0
        ShowText = False
        Text = '119111901590'
        WideBarRatio = 1.000000000000000000
        Zoom = 1.600000000000000000
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clBlack
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
      end
      object lblTyp: TfrxMemoView
        Left = 2.267716540000000000
        Top = 34.787415000000000000
        Width = 11.338590000000000000
        Height = 9.448825000000000000
        ShowHint = False
        DataField = 'Typ'
        DataSet = frxDBDataset1
        DataSetName = 'frxDBDataset1'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clBlack
        Font.Height = -7
        Font.Name = 'Arial'
        Font.Style = []
        Memo.UTF8W = (
          '[frxDBDataset1."Typ"]')
        ParentFont = False
      end
      object txtJahr: TfrxMemoView
        Left = 2.338590000000000000
        Top = 43.236240000000000000
        Width = 12.094488190000000000
        Height = 7.559060000000000000
        ShowHint = False
        DataField = 'Jahr'
        DataSet = frxDBDataset1
        DataSetName = 'frxDBDataset1'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clBlack
        Font.Height = -7
        Font.Name = 'Arial'
        Font.Style = []
        Memo.UTF8W = (
          '[frxDBDataset1."Jahr"]')
        ParentFont = False
      end
      object txtNr: TfrxMemoView
        Left = 13.566945000000000000
        Top = 34.677180000000000000
        Width = 139.842566060000000000
        Height = 18.897650000000000000
        ShowHint = False
        AutoWidth = True
        DataField = 'BelegNrKurz'
        DataSet = frxDBDataset1
        DataSetName = 'frxDBDataset1'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clBlack
        Font.Height = -13
        Font.Name = 'Arial'
        Font.Style = []
        Memo.UTF8W = (
          '[frxDBDataset1."BelegNrKurz"]')
        ParentFont = False
      end
    end
  end
  object frxDBDataset1: TfrxDBDataset
    UserName = 'frxDBDataset1'
    CloseDataSource = False
    FieldAliases.Strings = (
      'Barcode=Barcode'
      'BelegNrKurz=BelegNrKurz'
      'Typ=Typ'
      'Jahr=Jahr'
      'Monat=Monat'
      'Kunde=Kunde')
    OpenDataSource = False
    DataSet = dsEtikett
    BCDToCurrency = False
    Left = 959
    Top = 288
  end
  object dsEtikett: TClientDataSet
    Aggregates = <>
    Params = <>
    Left = 959
    Top = 240
    object dsEtikettBarcode: TStringField
      FieldName = 'Barcode'
      Size = 12
    end
    object dsEtikettBelegNrKurz: TStringField
      FieldName = 'BelegNrKurz'
      Size = 30
    end
    object dsEtikettTyp: TStringField
      FieldName = 'Typ'
      Size = 2
    end
    object dsEtikettJahr: TIntegerField
      FieldName = 'Jahr'
    end
    object dsEtikettMonat: TIntegerField
      FieldName = 'Monat'
    end
    object dsEtikettKunde: TStringField
      FieldName = 'Kunde'
    end
  end
  object frxBarCodeObject1: TfrxBarCodeObject
    Left = 959
    Top = 336
  end
  object popHoneytrace: TPopupMenu
    Left = 480
    Top = 552
    object HoneytraceDatenerzeugen1: TMenuItem
      Caption = 'Honeytrace-Daten erzeugen '
      OnClick = HoneytraceDatenerzeugen1Click
    end
    object KeineHoneytraceDatenerzeugen1: TMenuItem
      Caption = 'Keine Honeytrace-Daten erzeugen '
      OnClick = KeineHoneytraceDatenerzeugen1Click
    end
  end
  object mtPA: TClientDataSet
    Aggregates = <>
    Params = <>
    BeforeInsert = mtPABeforeInsert
    AfterScroll = mtPAAfterScroll
    OnNewRecord = mtPANewRecord
    Left = 696
    Top = 232
    object mtPAPA: TIntegerField
      FieldName = 'PA'
    end
    object mtPAAction: TSmallintField
      FieldName = 'Action'
    end
    object mtPAText: TMemoField
      FieldName = 'Text'
      BlobType = ftMemo
    end
    object mtPAPI: TLargeintField
      FieldName = 'PI'
    end
  end
  object srcPA: TJvDataSource
    DataSet = mtPA
    Left = 736
    Top = 231
  end
end
