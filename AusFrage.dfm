object AuswertFrage: TAuswertFrage
  Left = 483
  Top = 474
  BorderIcons = [biSystemMenu]
  BorderStyle = bsSingle
  Caption = 'Liste drucken'
  ClientHeight = 444
  ClientWidth = 392
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = True
  ShowHint = True
  OnActivate = FormActivate
  OnClose = FormClose
  OnCreate = FormCreate
  OnDeactivate = FormDeactivate
  OnKeyDown = MerkeKeyDown
  OnKeyPress = LInput
  PixelsPerInch = 96
  TextHeight = 13
  object Label1: TLabel
    Left = 8
    Top = 8
    Width = 380
    Height = 13
    Caption = 
      'Hier w'#228'hlen Sie den Druckbereich, die Sortierung und die gew'#252'nsc' +
      'hte Liste aus.'
  end
  object TabPage: TPageControl
    Left = 8
    Top = 32
    Width = 377
    Height = 345
    ActivePage = TabSheet1
    TabOrder = 0
    TabStop = False
    object TabSheet0: TTabSheet
      Caption = 'Zeitraum + Analysen'
      ImageIndex = 4
      ExplicitLeft = 0
      ExplicitTop = 0
      ExplicitWidth = 0
      ExplicitHeight = 0
      object Label19: TLabel
        Left = 8
        Top = 8
        Width = 113
        Height = 13
        Caption = 'Zeitraum 1. Spalte:  von'
      end
      object Label22: TLabel
        Left = 8
        Top = 80
        Width = 117
        Height = 13
        Caption = 'Kundennummer (0=alle) :'
      end
      object Label23: TLabel
        Left = 8
        Top = 144
        Width = 72
        Height = 13
        Caption = 'Herkunftsland :'
      end
      object Label24: TLabel
        Left = 8
        Top = 248
        Width = 103
        Height = 13
        Caption = 'Liste der Grenzwerte :'
      end
      object Label25: TLabel
        Left = 8
        Top = 168
        Width = 107
        Height = 13
        Caption = 'Liste der Analysearten:'
      end
      object Label20: TLabel
        Left = 208
        Top = 8
        Width = 13
        Height = 13
        Caption = 'bis'
      end
      object Label21: TLabel
        Left = 8
        Top = 32
        Width = 113
        Height = 13
        Caption = 'Zeitraum 2. Spalte:  von'
      end
      object Label26: TLabel
        Left = 8
        Top = 56
        Width = 113
        Height = 13
        Caption = 'Zeitraum 3. Spalte:  von'
      end
      object Label27: TLabel
        Left = 208
        Top = 32
        Width = 13
        Height = 13
        Caption = 'bis'
      end
      object Label28: TLabel
        Left = 208
        Top = 56
        Width = 13
        Height = 13
        Caption = 'bis'
      end
      object Label11: TLabel
        Left = 8
        Top = 280
        Width = 106
        Height = 13
        Caption = 'Name der Excel-Datei:'
      end
      object Von331: TEdit
        Left = 128
        Top = 4
        Width = 65
        Height = 21
        Hint = '|Von-Datum eingeben'
        TabOrder = 0
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Herkunftsland3: TComboBox
        Left = 128
        Top = 141
        Width = 185
        Height = 21
        TabOrder = 1
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object GrenzwertListe3: TEdit
        Left = 128
        Top = 244
        Width = 145
        Height = 21
        Hint = 
          '|Obergrenzen f'#252'r Statistik-Wert, durch Komma getrennt z.B. 0.1, ' +
          '0.5, 1.0, 5.0'
        TabOrder = 2
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Analysearten3: TMemo
        Left = 128
        Top = 168
        Width = 185
        Height = 69
        TabOrder = 3
      end
      object Bis331: TEdit
        Left = 232
        Top = 4
        Width = 65
        Height = 21
        Hint = '|Bis-Datum eingeben'
        TabOrder = 4
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Von332: TEdit
        Left = 128
        Top = 28
        Width = 65
        Height = 21
        Hint = '|Von-Datum eingeben'
        TabOrder = 5
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Von333: TEdit
        Left = 128
        Top = 52
        Width = 65
        Height = 21
        Hint = '|Von-Datum eingeben'
        TabOrder = 6
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Bis332: TEdit
        Left = 232
        Top = 28
        Width = 65
        Height = 21
        Hint = '|Bis-Datum eingeben'
        TabOrder = 7
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Bis333: TEdit
        Left = 232
        Top = 52
        Width = 65
        Height = 21
        Hint = '|Bis-Datum eingeben'
        TabOrder = 8
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object KuNr3: TMemo
        Left = 128
        Top = 80
        Width = 185
        Height = 55
        Hint = '|Liste der Kundennummern eingeben'
        TabOrder = 9
      end
      object MitPiBox: TCheckBox
        Left = 296
        Top = 280
        Width = 49
        Height = 17
        Caption = 'mit PI'
        TabOrder = 10
      end
      object ExcelName2: TEdit
        Left = 128
        Top = 276
        Width = 145
        Height = 21
        Hint = '|Pfad und Name der Excel-Datei, falls notwendig'
        TabOrder = 11
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object MitNullwerteBox: TCheckBox
        Left = 296
        Top = 248
        Width = 65
        Height = 17
        Hint = '|Nullwerte und alle Werte kleiner als 1. Grenzwert'
        Caption = 'Nullwerte'
        TabOrder = 12
        Visible = False
      end
    end
    object TabSheet1: TTabSheet
      Caption = 'Offene Proben'
      ImageIndex = 1
      ExplicitLeft = 0
      ExplicitTop = 0
      ExplicitWidth = 0
      ExplicitHeight = 0
      object Label2: TLabel
        Left = 8
        Top = 152
        Width = 107
        Height = 13
        Caption = 'Liste der Analysearten:'
      end
      object Label3: TLabel
        Left = 15
        Top = 187
        Width = 100
        Height = 13
        Caption = '(ohne Eingabe = alle)'
      end
      object Label4: TLabel
        Left = 8
        Top = 6
        Width = 355
        Height = 33
        AutoSize = False
        Caption = 
          'An dieser Stelle werden die offenen Proben gesucht und je Analys' +
          'eart aufgelistet.'
        WordWrap = True
      end
      object Label5: TLabel
        Left = 8
        Top = 39
        Width = 113
        Height = 73
        AutoSize = False
        Caption = 
          'Es gibt zwei Erscheinungsarten, entweder nach PI-Nummer oder nac' +
          'h Termin sortiert.'
        WordWrap = True
      end
      object Label10: TLabel
        Left = 8
        Top = 168
        Width = 106
        Height = 13
        Caption = 'vollst'#228'ndige 8-stell. Nr.'
      end
      object Label30: TLabel
        Left = 23
        Top = 125
        Width = 88
        Height = 13
        Caption = 'Gespeicherte Liste'
      end
      object OffenAnalysenMemo: TMemo
        Left = 121
        Top = 155
        Width = 177
        Height = 129
        TabOrder = 0
      end
      object Sortierung: TRadioGroup
        Left = 127
        Top = 34
        Width = 177
        Height = 78
        Caption = 'Sortierung'
        Items.Strings = (
          'nach PI-Nummer'
          'nach Termin')
        TabOrder = 1
      end
      object SuchButton1: TButton
        Left = 304
        Top = 152
        Width = 59
        Height = 25
        Caption = 'Suchen'
        TabOrder = 2
        OnClick = SuchButton1Click
      end
      object CheckExcel: TCheckBox
        Left = 17
        Top = 227
        Width = 97
        Height = 17
        Caption = 'Excel Ausgabe'
        TabOrder = 3
      end
      object CheckWorklistDB: TCheckBox
        Left = 3
        Top = 291
        Width = 134
        Height = 17
        Caption = 'DB-Worklist '#252'bertragen'
        TabOrder = 4
      end
      object txtDBWorklistName: TEdit
        Left = 135
        Top = 290
        Width = 215
        Height = 21
        Hint = '|Pfad und Name der Excel-Datei, falls notwendig'
        MaxLength = 40
        TabOrder = 5
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object cmbUserAnalysisList: TComboBox
        Left = 121
        Top = 122
        Width = 177
        Height = 21
        TabOrder = 6
        OnChange = fillOffenAnalysenMemo
      end
    end
    object TabSheet2: TTabSheet
      Caption = 'Proben eines Kunden'
      ImageIndex = 2
      ExplicitLeft = 0
      ExplicitTop = 0
      ExplicitWidth = 0
      ExplicitHeight = 0
      object Label6: TLabel
        Left = 208
        Top = 8
        Width = 13
        Height = 13
        Caption = 'bis'
      end
      object Label7: TLabel
        Left = 8
        Top = 8
        Width = 74
        Height = 13
        Caption = 'Zeitraum :   von'
      end
      object Label8: TLabel
        Left = 8
        Top = 48
        Width = 117
        Height = 13
        Caption = 'Kundennummer (0=alle) :'
      end
      object Label9: TLabel
        Left = 8
        Top = 144
        Width = 106
        Height = 13
        Caption = 'Name der Excel-Datei:'
      end
      object KuVonDat: TEdit
        Left = 128
        Top = 4
        Width = 65
        Height = 21
        Hint = '|Von-Datum eingeben'
        TabOrder = 0
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object KuBisDat: TEdit
        Left = 232
        Top = 4
        Width = 65
        Height = 21
        Hint = '|Bis-Datum eingeben'
        TabOrder = 1
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object KuExcel: TEdit
        Left = 128
        Top = 140
        Width = 145
        Height = 21
        Hint = '|Pfad und Name der Excel-Datei, falls notwendig'
        TabOrder = 2
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object KuNr: TEdit
        Left = 128
        Top = 44
        Width = 145
        Height = 21
        Hint = 
          '|Obergrenzen f'#252'r Statistik-Wert, durch Komma getrennt z.B. 0.1, ' +
          '0.5, 1.0, 5.0'
        TabOrder = 3
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object KuDetailliert: TCheckBox
        Left = 8
        Top = 71
        Width = 271
        Height = 17
        Alignment = taLeftJustify
        Caption = 'detaillierte Auswertung mit allen Einzelergebnissen'
        TabOrder = 4
        Visible = False
      end
    end
    object TabSheet3: TTabSheet
      Caption = 'Versandliste'
      ImageIndex = 3
      ExplicitLeft = 0
      ExplicitTop = 0
      ExplicitWidth = 0
      ExplicitHeight = 0
      object Label12: TLabel
        Left = 49
        Top = 32
        Width = 37
        Height = 13
        Caption = 'Datum: '
      end
      object Label13: TLabel
        Left = 49
        Top = 67
        Width = 94
        Height = 13
        Caption = 'Unterauftragnehmer'
      end
      object Label14: TLabel
        Left = 49
        Top = 86
        Width = 45
        Height = 13
        Caption = 'leer = alle'
      end
      object CheckExcel1: TCheckBox
        Left = 49
        Top = 119
        Width = 97
        Height = 17
        Caption = 'Excel Ausgabe'
        TabOrder = 0
      end
      object VDatum: TEdit
        Left = 92
        Top = 29
        Width = 77
        Height = 21
        Hint = '|Datum eingeben'
        TabOrder = 1
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object UAuftrNehmer: TComboBox
        Left = 149
        Top = 64
        Width = 145
        Height = 21
        TabOrder = 2
      end
      object CheckNachuntersuchung: TCheckBox
        Left = 49
        Top = 142
        Width = 120
        Height = 17
        Caption = 'Nachuntersuchung'
        TabOrder = 3
      end
    end
    object TabSheet4: TTabSheet
      Caption = 'Infos f'#252'r einen Kunden (offen, gerade fertig)'
      ImageIndex = 4
      ExplicitLeft = 0
      ExplicitTop = 0
      ExplicitWidth = 0
      ExplicitHeight = 0
      object Label15: TLabel
        Left = 32
        Top = 35
        Width = 74
        Height = 13
        Caption = 'Kundennummer'
      end
      object Label16: TLabel
        Left = 32
        Top = 54
        Width = 49
        Height = 13
        Caption = 'Leer = alle'
      end
      object KuNr2: TComboBox
        Left = 134
        Top = 32
        Width = 145
        Height = 21
        TabOrder = 0
      end
    end
    object TabSheet5: TTabSheet
      Caption = 'Export Pr'#252'fberichte'
      ImageIndex = 5
      ExplicitLeft = 0
      ExplicitTop = 0
      ExplicitWidth = 0
      ExplicitHeight = 0
      object Label17: TLabel
        Left = 56
        Top = 50
        Width = 100
        Height = 13
        Caption = 'Pr'#252'fauftragsnummer: '
      end
      object PANr: TEdit
        Left = 162
        Top = 47
        Width = 121
        Height = 21
        TabOrder = 0
      end
    end
    object TabSheetPiInLabor: TTabSheet
      Caption = 'Eingang / Ausgang von Proben in Labor'
      ImageIndex = 6
      ExplicitLeft = 0
      ExplicitTop = 0
      ExplicitWidth = 0
      ExplicitHeight = 0
      object Label18: TLabel
        Left = 16
        Top = 122
        Width = 154
        Height = 13
        Caption = 'Proben-Begleitschein Strichkode'
      end
      object LblPIInLab_BenutzerName: TLabel
        Left = 32
        Top = 33
        Width = 73
        Height = 13
        Caption = 'Benutzer Name'
      end
      object LblPIInLab_DatumZeit: TLabel
        Left = 240
        Top = 33
        Width = 73
        Height = 13
        Caption = 'Datum und Zeit'
      end
      object Label29: TLabel
        Left = 32
        Top = 66
        Width = 41
        Height = 13
        Caption = 'T'#228'tigkeit'
      end
      object LblPIInLab_Mitteilung: TLabel
        Left = 16
        Top = 161
        Width = 350
        Height = 128
        AutoSize = False
        Caption = 'Mitteilung:'
        WordWrap = True
      end
      object TxtPIInLab_PbNummer: TEdit
        Left = 176
        Top = 119
        Width = 121
        Height = 21
        TabOrder = 0
      end
      object CmbPIInLab_InAus: TComboBox
        Left = 88
        Top = 63
        Width = 121
        Height = 21
        TabOrder = 1
        OnChange = CmbPIInLab_InAus1OnChange
      end
      object PersonImLaborKuerzelBox: TComboBox
        Left = 131
        Top = 30
        Width = 78
        Height = 21
        AutoCompleteDelay = 2000
        Style = csDropDownList
        DropDownCount = 15
        TabOrder = 2
        OnChange = PersonImLaborKuerzelBox1OnChange
        OnKeyDown = MerkeKeyDown
      end
      object CmdPIInLab_OK: TButton
        Left = 303
        Top = 117
        Width = 58
        Height = 25
        Caption = 'OK'
        Default = True
        TabOrder = 3
        OnClick = TxtPIInLab_PbNummer1OnExit
      end
    end
    object TabSheetPBGenehmingen: TTabSheet
      Caption = 'PB Genehmingen'
      ImageIndex = 7
      ExplicitLeft = 0
      ExplicitTop = 0
      ExplicitWidth = 0
      ExplicitHeight = 0
      object LblPBGnhm_Benutzer: TLabel
        Left = 146
        Top = 22
        Width = 73
        Height = 13
        Caption = 'Benutzer Name'
      end
      object LblPBGnhm_Datum: TLabel
        Left = 32
        Top = 22
        Width = 73
        Height = 13
        Caption = 'Datum und Zeit'
      end
      object LblPBGnhm_Code: TLabel
        Left = 32
        Top = 90
        Width = 124
        Height = 13
        Caption = 'Pr'#252'fbeicht Strichkode'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -11
        Font.Name = 'MS Sans Serif'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object LblPBGnhm_Mitteilung: TLabel
        Left = 32
        Top = 121
        Width = 48
        Height = 13
        Caption = 'Mitteilung:'
      end
      object TxtPBGnhm_PbNummer: TEdit
        Left = 162
        Top = 87
        Width = 121
        Height = 21
        TabOrder = 0
      end
      object CmdPBGnhm_OK: TButton
        Left = 289
        Top = 85
        Width = 58
        Height = 25
        Caption = 'OK'
        Default = True
        TabOrder = 1
        OnClick = CmdPBGnhm_OKClick
      end
      object ChkPBGnhm_Genehm: TCheckBox
        Left = 32
        Top = 52
        Width = 235
        Height = 17
        Caption = 'PB genehmigt ohne Unterschrift stellen'
        Checked = True
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -11
        Font.Name = 'MS Sans Serif'
        Font.Style = [fsBold]
        ParentFont = False
        State = cbChecked
        TabOrder = 2
        OnClick = ChkPBGnhm_GenehmClick
      end
      object LvwPBGnhm_Letztes: TListView
        Left = 3
        Top = 144
        Width = 361
        Height = 166
        BorderWidth = 1
        Columns = <
          item
            Caption = 'SortCol'
            Width = 0
          end
          item
            Caption = 'Ordnung'
            MaxWidth = 55
            MinWidth = 55
            Width = 55
          end
          item
            Caption = 'Tat'
            MaxWidth = 85
            Width = 85
          end
          item
            Caption = 'Pr'#252'fberichte'
            MaxWidth = 88
            Width = 88
          end
          item
            Caption = 'PI'
            MaxWidth = 100
            Width = 100
          end>
        ReadOnly = True
        SortType = stBoth
        TabOrder = 3
        ViewStyle = vsReport
      end
    end
  end
  object StatusZeile: TStatusBar
    Left = 0
    Top = 425
    Width = 392
    Height = 19
    Panels = <
      item
        Width = 30
      end
      item
        Width = 320
      end
      item
        Width = 50
      end>
    SizeGrip = False
  end
  object CheckDrucker: TCheckBox
    Left = 8
    Top = 395
    Width = 185
    Height = 17
    Hint = '|sofort drucken oder Vorschau auf dem Bildschirm'
    Caption = 'Vorschau und &Druckerauswahl'
    Checked = True
    State = cbChecked
    TabOrder = 2
    OnClick = CheckDruckerClick
    OnKeyDown = MerkeKeyDown
    OnKeyPress = LInput
  end
  object OkButton: TButton
    Left = 220
    Top = 394
    Width = 75
    Height = 25
    Hint = 
      'mit dem Druck beginnen| Einstellungen akzeptieren und mit dem Dr' +
      'uck beginnen'
    Caption = '&OK'
    TabOrder = 3
    OnClick = OkButtonClick
    OnKeyDown = MerkeKeyDown
    OnKeyPress = LInput
  end
  object ErrButton: TButton
    Left = 309
    Top = 394
    Width = 75
    Height = 25
    Hint = 'nicht drucken|keinen Druckvorgang beginnen'
    Cancel = True
    Caption = 'Abbr&echen'
    TabOrder = 4
    OnClick = ErrButtonClick
    OnKeyDown = MerkeKeyDown
    OnKeyPress = LInput
  end
end
