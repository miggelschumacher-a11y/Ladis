object KundenStamm: TKundenStamm
  Left = 777
  Top = 537
  BorderIcons = [biSystemMenu, biMinimize, biHelp]
  BorderStyle = bsSingle
  Caption = 'Eingabe/Korrektur eines Kunden'
  ClientHeight = 485
  ClientWidth = 1155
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
  OnCloseQuery = FormCloseQuery
  OnCreate = JobEintragen
  OnDestroy = FormDestroy
  OnDeactivate = FormDeactivate
  OnKeyDown = MerkeKeyDown
  OnKeyPress = LInput
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object TabPage: TPageControl
    AlignWithMargins = True
    Left = 10
    Top = 73
    Width = 1135
    Height = 324
    Margins.Left = 10
    Margins.Top = 0
    Margins.Right = 10
    Margins.Bottom = 0
    ActivePage = TabFaktu
    Align = alClient
    TabOrder = 0
    object TabAdresse: TTabSheet
      Caption = 'Adresse'
      object Label1: TLabel
        Left = 8
        Top = 68
        Width = 57
        Height = 13
        Caption = 'Stra'#223'e, Nr. :'
      end
      object Label2: TLabel
        Left = 96
        Top = 92
        Width = 20
        Height = 13
        Caption = 'Ort :'
      end
      object Label3: TLabel
        Left = 8
        Top = 140
        Width = 42
        Height = 13
        Caption = 'Telefon :'
      end
      object Label4: TLabel
        Left = 8
        Top = 164
        Width = 41
        Height = 13
        Caption = 'Telefax :'
      end
      object Label7: TLabel
        Left = 8
        Top = 20
        Width = 75
        Height = 13
        Caption = 'Adre'#223'-Zusatz 1:'
      end
      object Label8: TLabel
        Left = 344
        Top = 12
        Width = 83
        Height = 13
        Caption = 'Internet-Adresse :'
      end
      object Label6: TLabel
        Left = 344
        Top = 36
        Width = 69
        Height = 13
        Caption = 'eMail-Adresse:'
      end
      object Label28: TLabel
        Left = 8
        Top = 92
        Width = 26
        Height = 13
        Caption = 'PLZ :'
      end
      object Label29: TLabel
        Left = 8
        Top = 116
        Width = 44
        Height = 13
        Caption = 'Ausland :'
      end
      object Label30: TLabel
        Left = 343
        Top = 99
        Width = 39
        Height = 13
        Caption = 'Notizen:'
      end
      object Bevel3: TBevel
        Left = 328
        Top = 8
        Width = 9
        Height = 219
        Shape = bsLeftLine
      end
      object Label36: TLabel
        Left = 8
        Top = 188
        Width = 71
        Height = 13
        Caption = 'PLZ (Postfach)'
      end
      object Label37: TLabel
        Left = 174
        Top = 188
        Width = 48
        Height = 13
        Caption = 'Postfach :'
      end
      object Label63: TLabel
        Left = 8
        Top = 44
        Width = 75
        Height = 13
        Caption = 'Adre'#223'-Zusatz 2:'
      end
      object lABeMail: TLabel
        Left = 344
        Top = 60
        Width = 48
        Height = 13
        Caption = 'AB-eMail::'
      end
      object Label78: TLabel
        Left = 656
        Top = 278
        Width = 82
        Height = 13
        Caption = 'PB-Export in CSV'
      end
      object Label81: TLabel
        Left = 656
        Top = 255
        Width = 63
        Height = 13
        Caption = 'PB-Erstellung'
      end
      object Label82: TLabel
        Left = 907
        Top = 11
        Width = 55
        Height = 13
        Caption = 'Honeytrace'
      end
      object Strasse: TEdit
        Left = 88
        Top = 64
        Width = 225
        Height = 21
        MaxLength = 40
        TabOrder = 2
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Ort: TEdit
        Left = 120
        Top = 88
        Width = 193
        Height = 21
        MaxLength = 30
        TabOrder = 4
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Telefon: TEdit
        Left = 88
        Top = 136
        Width = 153
        Height = 21
        Hint = 
          '|in der Form: Vorwahl / Anschlu'#223' - Durchwahl  (z.B. 0421/6572-71' +
          ')'
        MaxLength = 20
        TabOrder = 15
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Telefax: TEdit
        Left = 88
        Top = 160
        Width = 153
        Height = 21
        MaxLength = 20
        TabOrder = 16
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Zusatz1: TEdit
        Left = 88
        Top = 16
        Width = 225
        Height = 21
        MaxLength = 30
        TabOrder = 0
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object eMail: TEdit
        Left = 432
        Top = 32
        Width = 217
        Height = 21
        Hint = '|EMail-Adresse dieser Firma f'#252'r allgemeinen Schriftverkehr'
        MaxLength = 40
        TabOrder = 12
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object PLZ: TEdit
        Left = 40
        Top = 88
        Width = 49
        Height = 21
        MaxLength = 10
        TabOrder = 3
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object HauptNotiz: TMemo
        Left = 344
        Top = 112
        Width = 305
        Height = 74
        MaxLength = 200
        TabOrder = 13
        WantTabs = True
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object PlzPostfach: TEdit
        Left = 88
        Top = 184
        Width = 57
        Height = 21
        MaxLength = 10
        TabOrder = 9
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Postfach: TEdit
        Left = 224
        Top = 184
        Width = 57
        Height = 21
        MaxLength = 10
        TabOrder = 10
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Internet: TEdit
        Left = 432
        Top = 8
        Width = 217
        Height = 21
        Hint = '|Internet-Adresse dieser Firma hinterlegen'
        MaxLength = 60
        TabOrder = 11
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object LandKz: TEdit
        Left = 256
        Top = 112
        Width = 25
        Height = 21
        Hint = '|Ausland-Kennzeichen f'#252'r Statistiken angeben'
        TabStop = False
        TabOrder = 6
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Land: TComboBox
        Left = 88
        Top = 112
        Width = 153
        Height = 21
        Hint = '|Ausland im Klartext aus Liste aussuchen, z.B. Italien'
        TabOrder = 5
        OnExit = LandExit
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Zusatz2: TEdit
        Left = 88
        Top = 40
        Width = 225
        Height = 21
        MaxLength = 40
        TabOrder = 1
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object tABeMail: TEdit
        Left = 432
        Top = 56
        Width = 217
        Height = 21
        Hint = '|EMail-Adresse dieser Firma f'#252'r Auftragsbest'#228'tigung'
        MaxLength = 200
        TabOrder = 14
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object InfoExtraKostenPB: TCheckBox
        Left = 343
        Top = 80
        Width = 198
        Height = 17
        Caption = 'Kunde '#252'ber PB Extrakosten informiert'
        TabOrder = 7
        OnClick = InfoExtraKostenPBClick
      end
      object txtWerWann: TEdit
        Left = 542
        Top = 80
        Width = 107
        Height = 21
        Enabled = False
        TabOrder = 8
      end
      object chkGedruckPBNotig: TCheckBox
        Left = 655
        Top = 10
        Width = 198
        Height = 17
        Caption = 'Gedruckter Pr'#252'fbericht NICHT n'#246'tig'
        TabOrder = 17
      end
      object chbEinXML: TCheckBox
        Left = 655
        Top = 30
        Width = 149
        Height = 17
        Caption = 'Ein XML f'#252'r alle PB einer PI '
        TabOrder = 18
      end
      object chbPB_perFTP: TCheckBox
        Left = 655
        Top = 50
        Width = 134
        Height = 17
        Caption = 'PB per FTP versenden'
        TabOrder = 19
      end
      object chbAutoXML: TCheckBox
        Left = 655
        Top = 90
        Width = 97
        Height = 17
        Hint = 'XML automatisch im Auftrag setzen'
        Caption = 'Auto-XML'
        TabOrder = 20
      end
      object chbHeristo: TCheckBox
        Left = 655
        Top = 70
        Width = 159
        Height = 17
        Caption = 'PB f'#252'r Heristo erstellen'
        Enabled = False
        TabOrder = 21
      end
      object chbExportExcel: TCheckBox
        Left = 655
        Top = 110
        Width = 198
        Height = 17
        Caption = 'PB-Export in Excel'
        TabOrder = 22
      end
      object chbEigeneParameter: TCheckBox
        Left = 655
        Top = 131
        Width = 198
        Height = 17
        Caption = 'Export - Eigene Parameter'
        TabOrder = 23
      end
      object chbKeineGedruckteRg: TCheckBox
        Left = 656
        Top = 151
        Width = 198
        Height = 17
        Caption = 'Gedruckte Rechnung NICHT n'#246'tig'
        TabOrder = 24
      end
      object chbAutoUnterschriftPB: TJvDBCheckBox
        Left = 656
        Top = 171
        Width = 198
        Height = 17
        Caption = 'Auto-Unterschrift bei Druck-PB'
        DataField = 'AutoUnterschriftPB'
        DataSource = srcKunde
        TabOrder = 25
        ValueChecked = '1'
        ValueUnchecked = '0'
      end
      object chbWirkstoff: TJvDBCheckBox
        Left = 656
        Top = 191
        Width = 198
        Height = 17
        Caption = 'Wirkstoffe in PB-PDF einbinden'
        DataField = 'WirkstoffeInPB'
        DataSource = srcKunde
        TabOrder = 26
        ValueChecked = '1'
        ValueUnchecked = '0'
      end
      object chbAnalysenameInPbDateiname: TJvDBCheckBox
        Left = 656
        Top = 211
        Width = 198
        Height = 17
        Hint = 'Nur bei PB-Einzeldruck'
        Caption = 'Analysename in PB-Dateiname'
        DataField = 'AnalyseNameInPbDateiname'
        DataSource = srcKunde
        TabOrder = 27
        ValueChecked = '1'
        ValueUnchecked = '0'
      end
      object chbProbenbezeichnungInPbName: TCheckBox
        Left = 656
        Top = 232
        Width = 198
        Height = 17
        Caption = 'Probenbezeichnung #1 PB-Name'
        TabOrder = 28
      end
      object cmbCsvExport: TJvDBComboBox
        Left = 747
        Top = 272
        Width = 145
        Height = 21
        DataField = 'CsvExport'
        DataSource = srcKunde
        TabOrder = 29
        ListSettings.OutfilteredValueFont.Charset = DEFAULT_CHARSET
        ListSettings.OutfilteredValueFont.Color = clRed
        ListSettings.OutfilteredValueFont.Height = -11
        ListSettings.OutfilteredValueFont.Name = 'Tahoma'
        ListSettings.OutfilteredValueFont.Style = []
      end
      object cmbReportRequest: TJvDBComboBox
        Left = 747
        Top = 249
        Width = 145
        Height = 21
        DataField = 'KompletterAuftragInPB'
        DataSource = srcKunde
        TabOrder = 30
        ListSettings.OutfilteredValueFont.Charset = DEFAULT_CHARSET
        ListSettings.OutfilteredValueFont.Color = clRed
        ListSettings.OutfilteredValueFont.Height = -11
        ListSettings.OutfilteredValueFont.Name = 'Tahoma'
        ListSettings.OutfilteredValueFont.Style = []
      end
      object JvDBCheckBox4: TJvDBCheckBox
        Left = 907
        Top = 36
        Width = 70
        Height = 17
        Hint = 'CSV-Daten f'#252'r Pollen-Analysen erzeugen'
        Caption = 'Polle-CSV'
        DataField = 'PolleCSV'
        DataSource = srcKunde
        ParentShowHint = False
        ShowHint = True
        TabOrder = 31
        ValueChecked = '1'
        ValueUnchecked = '0'
        Visible = False
      end
      object cmbHoneytrace: TJvDBComboBox
        Left = 976
        Top = 7
        Width = 145
        Height = 21
        DataField = 'Honeytrace'
        DataSource = srcKunde
        TabOrder = 32
        ListSettings.OutfilteredValueFont.Charset = DEFAULT_CHARSET
        ListSettings.OutfilteredValueFont.Color = clRed
        ListSettings.OutfilteredValueFont.Height = -11
        ListSettings.OutfilteredValueFont.Name = 'Tahoma'
        ListSettings.OutfilteredValueFont.Style = []
      end
    end
    object TabAnsprech: TTabSheet
      Caption = 'Ansprechpartner'
      ImageIndex = 1
      object Label12: TLabel
        Left = 8
        Top = 6
        Width = 118
        Height = 13
        Caption = 'Ansprechpartner w'#228'hlen:'
      end
      object Label13: TLabel
        Left = 216
        Top = 6
        Width = 326
        Height = 13
        Caption = 
          'Bitte die Daten des Ansprechpartners m'#246'glichst vollst'#228'ndig einge' +
          'ben:'
      end
      object AnsprechWahl: TListBox
        Left = 8
        Top = 24
        Width = 145
        Height = 185
        Style = lbOwnerDrawFixed
        Columns = 1
        ItemHeight = 15
        Items.Strings = (
          '1. Eingabe'
          '2. Eingabe'
          '3. Eingabe'
          '4. Eingabe'
          '5. Eingabe'
          '6. Eingabe'
          '7. Eingabe'
          '8. Eingabe'
          '9. Eingabe'
          '10. Eingabe')
        TabOrder = 1
        OnClick = AnsprechWahlClick
        OnDblClick = AnsprechWahlDblClick
        OnEnter = AnsprechWahlEnter
        OnExit = AnsprechExitClick
        OnKeyDown = MerkeKeyDown
      end
      object Ansprechbox: TGroupBox
        Left = 160
        Top = 20
        Width = 481
        Height = 189
        Caption = 'Nr.1'
        TabOrder = 0
        object Label14: TLabel
          Left = 8
          Top = 19
          Width = 40
          Height = 13
          Caption = 'Anrede :'
        end
        object Label15: TLabel
          Left = 8
          Top = 43
          Width = 26
          Height = 13
          Caption = 'Titel :'
        end
        object Label16: TLabel
          Left = 8
          Top = 91
          Width = 45
          Height = 13
          Caption = 'Vorname:'
        end
        object Label17: TLabel
          Left = 8
          Top = 67
          Width = 34
          Height = 13
          Caption = 'Name :'
        end
        object Label18: TLabel
          Left = 8
          Top = 115
          Width = 42
          Height = 13
          Caption = 'Telefon :'
        end
        object Label19: TLabel
          Left = 8
          Top = 139
          Width = 41
          Height = 13
          Caption = 'Telefax :'
        end
        object Label20: TLabel
          Left = 8
          Top = 163
          Width = 34
          Height = 13
          Caption = 'Handy:'
        end
        object Label21: TLabel
          Left = 240
          Top = 11
          Width = 42
          Height = 13
          Caption = 'Notizen :'
        end
        object Label22: TLabel
          Left = 240
          Top = 147
          Width = 72
          Height = 13
          Caption = 'eMail-Adresse :'
        end
        object Label23: TLabel
          Left = 240
          Top = 115
          Width = 57
          Height = 13
          Caption = 'Briefanrede:'
        end
        object AnAnredeBox: TComboBox
          Left = 56
          Top = 16
          Width = 161
          Height = 21
          Style = csDropDownList
          DropDownCount = 10
          TabOrder = 0
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
          Items.Strings = (
            'Herr'
            'Frau')
        end
        object AnTitel: TEdit
          Left = 56
          Top = 40
          Width = 161
          Height = 21
          Hint = '|z.B. Dr. oder Prof.Dr.med.'
          AutoSize = False
          TabOrder = 1
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
        object AnVorname: TEdit
          Left = 56
          Top = 88
          Width = 161
          Height = 21
          AutoSize = False
          TabOrder = 3
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
        object AnName: TEdit
          Left = 56
          Top = 64
          Width = 161
          Height = 21
          Hint = '|einschlie'#223'lich Namensvorsatzworte wie "von", "van der" usw.'
          AutoSize = False
          TabOrder = 2
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
        object AnTelefon: TEdit
          Left = 56
          Top = 112
          Width = 161
          Height = 21
          Hint = 
            '|in der Form: Vorwahl / Anschlu'#223' - Durchwahl (falls von Firmen-T' +
            'elefon verschieden)'
          AutoSize = False
          TabOrder = 4
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
        object AnTelefax: TEdit
          Left = 56
          Top = 136
          Width = 161
          Height = 21
          AutoSize = False
          TabOrder = 5
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
        object AnHandy: TEdit
          Left = 56
          Top = 160
          Width = 161
          Height = 21
          AutoSize = False
          TabOrder = 6
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
        object AnNotiz: TMemo
          Left = 240
          Top = 24
          Width = 233
          Height = 89
          MaxLength = 250
          TabOrder = 7
          WantTabs = True
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
        object AnEmail: TEdit
          Left = 240
          Top = 160
          Width = 233
          Height = 21
          AutoSize = False
          TabOrder = 9
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
        object AnBriefanredeBox: TComboBox
          Left = 240
          Top = 128
          Width = 233
          Height = 21
          DropDownCount = 10
          TabOrder = 8
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
          Items.Strings = (
            'Sehr geehrter Herr'
            'Sehr geehrte Frau'
            'Sehr geehrte Damen und Herren,')
        end
      end
    end
    object TabAbsender: TTabSheet
      Caption = 'Bank'
      ImageIndex = 3
      object Label9: TLabel
        Left = 8
        Top = 18
        Width = 80
        Height = 13
        Caption = 'Name der Bank :'
      end
      object Label10: TLabel
        Left = 8
        Top = 74
        Width = 71
        Height = 13
        Caption = 'Kontonummer :'
      end
      object Label11: TLabel
        Left = 208
        Top = 74
        Width = 63
        Height = 13
        Caption = 'Bankleitzahl :'
      end
      object Label5: TLabel
        Left = 408
        Top = 32
        Width = 192
        Height = 13
        Caption = 'Zus'#228'tzliche ISDN-Erkennungsnummern :'
      end
      object Bevel5: TBevel
        Left = 328
        Top = 8
        Width = 9
        Height = 201
        Shape = bsLeftLine
      end
      object BankName: TEdit
        Left = 8
        Top = 32
        Width = 281
        Height = 21
        Hint = '|Absender-Zeile wird z.B. auf '#220'berweisungen ben'#246'tigt'
        MaxLength = 40
        TabOrder = 0
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object KontoNr: TEdit
        Left = 8
        Top = 88
        Width = 97
        Height = 21
        MaxLength = 10
        TabOrder = 1
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object BLZ: TEdit
        Left = 208
        Top = 88
        Width = 81
        Height = 21
        MaxLength = 8
        TabOrder = 2
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Lastschrift: TCheckBox
        Left = 8
        Top = 144
        Width = 169
        Height = 17
        Caption = 'Lastschrift-Einzug erlaubt'
        TabOrder = 3
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object IsdnNummern: TMemo
        Left = 408
        Top = 48
        Width = 193
        Height = 129
        TabOrder = 4
        WantTabs = True
        WordWrap = False
        OnKeyDown = MerkeKeyDown
      end
    end
    object TabSonstiges: TTabSheet
      Caption = 'Sonstiges'
      ImageIndex = 4
      object Label24: TLabel
        Left = 631
        Top = 53
        Width = 34
        Height = 13
        Caption = 'Datum:'
      end
      object Label25: TLabel
        Left = 8
        Top = 124
        Width = 172
        Height = 13
        Caption = 'Unsere Nummer bei diesem Kunden:'
      end
      object Label26: TLabel
        Left = 144
        Top = 9
        Width = 41
        Height = 13
        Caption = 'Version :'
      end
      object Label27: TLabel
        Left = 631
        Top = 77
        Width = 34
        Height = 13
        Caption = 'Datum:'
      end
      object Bevel1: TBevel
        Left = 441
        Top = 25
        Width = 9
        Height = 201
        Shape = bsLeftLine
      end
      object Bevel2: TBevel
        Left = 62
        Top = 113
        Width = 698
        Height = 9
        Shape = bsBottomLine
      end
      object Label51: TLabel
        Left = 447
        Top = 159
        Width = 168
        Height = 13
        Caption = 'Sonderdarstellung in Pr'#252'fberichten :'
      end
      object Label52: TLabel
        Left = 471
        Top = 179
        Width = 139
        Height = 13
        Caption = 'Darstellung im Wertebereich :'
      end
      object Label53: TLabel
        Left = 471
        Top = 203
        Width = 148
        Height = 13
        Caption = 'Darstellung im Ergebnisbereich:'
      end
      object Label64: TLabel
        Left = 151
        Top = 33
        Width = 34
        Height = 13
        Caption = 'Datum:'
      end
      object Label67: TLabel
        Left = 456
        Top = 6
        Width = 170
        Height = 13
        Caption = 'Letztes Ausgabedatum an Sage-CL:'
      end
      object Label76: TLabel
        Left = 447
        Top = 128
        Width = 158
        Height = 13
        Caption = 'verl. Probenlagerzeit in Monaten :'
      end
      object Label79: TLabel
        Left = 11
        Top = 212
        Width = 94
        Height = 13
        Caption = 'Pr'#252'fberichtssprache'
      end
      object Label80: TLabel
        Left = 200
        Top = 191
        Width = 83
        Height = 13
        Caption = 'FTP- Verzeichnis:'
      end
      object BinKuLiNr: TEdit
        Left = 8
        Top = 137
        Width = 153
        Height = 21
        AutoSize = False
        MaxLength = 16
        TabOrder = 12
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object CheckKatalog: TCheckBox
        Left = 8
        Top = 8
        Width = 113
        Height = 17
        Caption = 'Preisliste erhalten'
        TabOrder = 0
      end
      object Version: TEdit
        Left = 192
        Top = 8
        Width = 81
        Height = 21
        AutoSize = False
        MaxLength = 16
        TabOrder = 4
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object CheckValoo: TCheckBox
        Left = 8
        Top = 32
        Width = 137
        Height = 17
        Caption = 'Pollen-Infoblatt erhalten'
        TabOrder = 1
      end
      object CheckBrief: TCheckBox
        Left = 8
        Top = 56
        Width = 137
        Height = 17
        Caption = 'Honig/Bienenprodukte'
        TabOrder = 2
      end
      object CheckMail1: TCheckBox
        Left = 479
        Top = 52
        Width = 129
        Height = 17
        Caption = 'Mailing-Kennzeichen 1'
        TabOrder = 23
      end
      object CheckMail2: TCheckBox
        Left = 479
        Top = 76
        Width = 129
        Height = 17
        Caption = 'Mailing-Kennzeichen 2'
        TabOrder = 17
      end
      object Mail1Dat: TEdit
        Left = 671
        Top = 50
        Width = 73
        Height = 21
        AutoSize = False
        MaxLength = 16
        TabOrder = 14
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Mail2Dat: TEdit
        Left = 671
        Top = 74
        Width = 73
        Height = 21
        AutoSize = False
        MaxLength = 18
        TabOrder = 15
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object CheckPharma: TCheckBox
        Left = 8
        Top = 80
        Width = 121
        Height = 17
        Caption = 'Pharma'
        TabOrder = 3
      end
      object Sprache: TRadioGroup
        Left = 8
        Top = 158
        Width = 153
        Height = 41
        Caption = 'Sprache'
        Columns = 2
        Items.Strings = (
          'deutsch'
          'englisch')
        TabOrder = 8
      end
      object SonderKz1: TComboBox
        Left = 621
        Top = 175
        Width = 137
        Height = 21
        Hint = '|0=normal, 1=k.B. statt n.n.'
        TabOrder = 18
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object SonderKz2: TComboBox
        Left = 621
        Top = 199
        Width = 137
        Height = 21
        Hint = '|0=normal, 1=ohne Bewertung'
        TabOrder = 19
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object SperrFlag: TCheckBox
        Left = 200
        Top = 124
        Width = 121
        Height = 18
        Hint = '|gibt einen Hinweis bei der n'#228'chsten Probeneingabe'
        Alignment = taLeftJustify
        Caption = 'Kunde ist gesperrt'
        TabOrder = 9
      end
      object Deaktiviert: TCheckBox
        Left = 200
        Top = 143
        Width = 121
        Height = 17
        Hint = '|erscheint in Listen oder wird unterdr'#252'ckt'
        Alignment = taLeftJustify
        Caption = 'Kunde ist deaktiviert'
        TabOrder = 10
      end
      object PollenInfoDatum: TEdit
        Left = 192
        Top = 32
        Width = 81
        Height = 21
        AutoSize = False
        MaxLength = 16
        TabOrder = 5
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object CheckPbstempeln: TCheckBox
        Left = 192
        Top = 58
        Width = 121
        Height = 17
        Caption = 'PB stempeln'
        TabOrder = 6
      end
      object VorlaeufigKz: TCheckBox
        Left = 200
        Top = 162
        Width = 121
        Height = 17
        Hint = 
          '|f'#252'r vorl'#228'ufige Kunden k'#246'nnen keine Proben eingegeben werden, nu' +
          'r Angebote sind m'#246'glich'
        Alignment = taLeftJustify
        Caption = 'vorl'#228'ufig, kein Kunde'
        TabOrder = 11
      end
      object SageDat: TEdit
        Left = 632
        Top = 2
        Width = 73
        Height = 21
        Hint = '|dieses Datum auf Null setzen, falls neue Ausgabe gew'#252'nscht'
        AutoSize = False
        MaxLength = 16
        TabOrder = 13
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object KeinAi: TCheckBox
        Left = 192
        Top = 80
        Width = 129
        Height = 17
        Hint = '|AI = Additional Information'
        Caption = 'AI-Bericht weglassen'
        TabOrder = 7
        OnClick = KeinAiClick
        OnEnter = KeinAiEnter
      end
      object ProbLagerZeit: TEdit
        Left = 671
        Top = 128
        Width = 73
        Height = 21
        AutoSize = False
        MaxLength = 18
        TabOrder = 16
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object chbSprache: TCheckListBox
        Left = 11
        Top = 228
        Width = 121
        Height = 34
        Hint = 'Pr'#252'fberichte werden in den ausgew'#228'hlten Sprachen erzeugt'
        BevelInner = bvNone
        BevelOuter = bvNone
        ItemHeight = 13
        Items.Strings = (
          'Deutsch'
          'Englisch')
        TabOrder = 20
      end
      object txtFTP: TEdit
        Left = 197
        Top = 210
        Width = 112
        Height = 21
        TabOrder = 21
      end
      object JvDBCheckBox2: TJvDBCheckBox
        Left = 192
        Top = 101
        Width = 236
        Height = 17
        Hint = 'Wird nur bei C13 verwendet'
        Caption = 'Zusatz-Info (AI) weglassen (C13 bzw. Text-AI)'
        DataField = 'ZusatzInfoWeglassen'
        DataSource = srcKunde
        TabOrder = 22
        ValueChecked = '1'
        ValueUnchecked = '0'
        OnChanging = JvDBCheckBox2Changing
      end
    end
    object TabLieferadresse: TTabSheet
      Caption = 'Liefer+Rechnungsanschrift'
      ImageIndex = 5
      object LieferBox: TGroupBox
        Left = 16
        Top = 24
        Width = 297
        Height = 169
        Caption = 'Lieferanschrift'
        TabOrder = 0
        object Label31: TLabel
          Left = 8
          Top = 44
          Width = 77
          Height = 13
          Caption = '2.Anschriftzeile :'
        end
        object Label34: TLabel
          Left = 8
          Top = 140
          Width = 41
          Height = 13
          Caption = 'Ausland:'
        end
        object Label32: TLabel
          Left = 8
          Top = 68
          Width = 57
          Height = 13
          Caption = 'Stra'#223'e, Nr. :'
        end
        object Label33: TLabel
          Left = 8
          Top = 92
          Width = 26
          Height = 13
          Caption = 'PLZ :'
        end
        object Label35: TLabel
          Left = 8
          Top = 116
          Width = 20
          Height = 13
          Caption = 'Ort :'
        end
        object Label48: TLabel
          Left = 8
          Top = 20
          Width = 77
          Height = 13
          Caption = '1.Anschriftzeile :'
        end
        object LiZusatz: TEdit
          Left = 88
          Top = 40
          Width = 193
          Height = 21
          MaxLength = 30
          TabOrder = 1
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
        object LiStrasse: TEdit
          Left = 88
          Top = 64
          Width = 193
          Height = 21
          MaxLength = 30
          TabOrder = 2
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
        object LiAusland: TEdit
          Left = 88
          Top = 136
          Width = 161
          Height = 21
          MaxLength = 20
          TabOrder = 5
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
        object LiOrt: TEdit
          Left = 88
          Top = 112
          Width = 193
          Height = 21
          MaxLength = 30
          TabOrder = 4
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
        object LiPlz: TEdit
          Left = 88
          Top = 88
          Width = 57
          Height = 21
          MaxLength = 10
          TabOrder = 3
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
        object LiFirma: TEdit
          Left = 88
          Top = 16
          Width = 193
          Height = 21
          MaxLength = 40
          TabOrder = 0
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
      end
      object RechnungBox: TGroupBox
        Left = 344
        Top = 24
        Width = 297
        Height = 169
        Caption = 'Rechnungsanschrift'
        TabOrder = 1
        object Label38: TLabel
          Left = 8
          Top = 44
          Width = 77
          Height = 13
          Caption = '2.Anschriftzeile :'
        end
        object Label39: TLabel
          Left = 8
          Top = 140
          Width = 41
          Height = 13
          Caption = 'Ausland:'
        end
        object Label40: TLabel
          Left = 8
          Top = 68
          Width = 57
          Height = 13
          Caption = 'Stra'#223'e, Nr. :'
        end
        object Label41: TLabel
          Left = 8
          Top = 92
          Width = 26
          Height = 13
          Caption = 'PLZ :'
        end
        object Label42: TLabel
          Left = 8
          Top = 116
          Width = 20
          Height = 13
          Caption = 'Ort :'
        end
        object Label43: TLabel
          Left = 8
          Top = 20
          Width = 77
          Height = 13
          Caption = '1.Anschriftzeile :'
        end
        object ReZusatz: TEdit
          Left = 88
          Top = 40
          Width = 193
          Height = 21
          MaxLength = 30
          TabOrder = 1
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
        object ReStrasse: TEdit
          Left = 88
          Top = 64
          Width = 193
          Height = 21
          MaxLength = 30
          TabOrder = 2
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
        object ReAusland: TEdit
          Left = 88
          Top = 136
          Width = 161
          Height = 21
          MaxLength = 20
          TabOrder = 5
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
        object ReOrt: TEdit
          Left = 88
          Top = 112
          Width = 193
          Height = 21
          MaxLength = 30
          TabOrder = 4
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
        object RePlz: TEdit
          Left = 88
          Top = 88
          Width = 57
          Height = 21
          MaxLength = 10
          TabOrder = 3
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
        object ReFirma: TEdit
          Left = 88
          Top = 16
          Width = 193
          Height = 21
          MaxLength = 40
          TabOrder = 0
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
      end
    end
    object TabBerichtsadresse: TTabSheet
      Caption = 'Berichtsanschrift'
      ImageIndex = 5
      object Label61: TLabel
        Left = 344
        Top = 8
        Width = 226
        Height = 13
        Caption = 'Notizen / Vereinbarungen zu den Pr'#252'fberichten:'
      end
      object Label65: TLabel
        Left = 344
        Top = 136
        Width = 309
        Height = 13
        Caption = 'Liste der EMail-Adressen, an die PDF-Pr'#252'fberichte gemailt werden'
      end
      object GroupBox1: TGroupBox
        Left = 16
        Top = 8
        Width = 297
        Height = 169
        Caption = 'Anschrift f'#252'r Berichte'
        TabOrder = 0
        object Label45: TLabel
          Left = 8
          Top = 140
          Width = 41
          Height = 13
          Caption = 'Ausland:'
        end
        object Label46: TLabel
          Left = 8
          Top = 68
          Width = 57
          Height = 13
          Caption = 'Stra'#223'e, Nr. :'
        end
        object Label47: TLabel
          Left = 8
          Top = 92
          Width = 26
          Height = 13
          Caption = 'PLZ :'
        end
        object Label49: TLabel
          Left = 8
          Top = 116
          Width = 20
          Height = 13
          Caption = 'Ort :'
        end
        object Label50: TLabel
          Left = 8
          Top = 20
          Width = 77
          Height = 13
          Caption = '1.Anschriftzeile :'
        end
        object Label44: TLabel
          Left = 8
          Top = 44
          Width = 77
          Height = 13
          Caption = '2.Anschriftzeile :'
        end
        object BeZusatz: TEdit
          Left = 88
          Top = 40
          Width = 193
          Height = 21
          MaxLength = 30
          TabOrder = 1
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
        object BeStrasse: TEdit
          Left = 88
          Top = 64
          Width = 193
          Height = 21
          MaxLength = 30
          TabOrder = 2
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
        object BeAusland: TEdit
          Left = 88
          Top = 136
          Width = 161
          Height = 21
          MaxLength = 20
          TabOrder = 5
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
        object BeOrt: TEdit
          Left = 88
          Top = 112
          Width = 193
          Height = 21
          MaxLength = 30
          TabOrder = 4
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
        object BePlz: TEdit
          Left = 88
          Top = 88
          Width = 57
          Height = 21
          MaxLength = 10
          TabOrder = 3
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
        object BeFirma: TEdit
          Left = 88
          Top = 16
          Width = 193
          Height = 21
          MaxLength = 40
          TabOrder = 0
          OnKeyDown = MerkeKeyDown
          OnKeyPress = LInput
        end
      end
      object PruefberichtNotizen: TMemo
        Left = 344
        Top = 24
        Width = 305
        Height = 105
        TabOrder = 1
        WantTabs = True
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object BerichtPdfEmail: TMemo
        Left = 344
        Top = 152
        Width = 305
        Height = 57
        TabOrder = 2
        WantTabs = True
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object PbPdfStattPi: TCheckBox
        Left = 10
        Top = 191
        Width = 321
        Height = 17
        Alignment = taLeftJustify
        Caption = 'PDF mit einzelnen PBs erzeugen, nicht als PI zusammengefasst'
        TabOrder = 3
      end
    end
    object TabNotiz: TTabSheet
      Caption = 'Vereinbarungen'
      ImageIndex = 6
      object Label62: TLabel
        Left = 8
        Top = 8
        Width = 265
        Height = 13
        Caption = 'Kundenvereinbarungen (beim Probeneingang abrufbar) :'
      end
      object Label69: TLabel
        Left = 336
        Top = 8
        Width = 213
        Height = 13
        Caption = 'Generelle Bemerkungen auf dem Pr'#252'fauftrag:'
      end
      object ProbeneingangNotizen: TMemo
        Left = 3
        Top = 26
        Width = 305
        Height = 177
        MaxLength = 800
        TabOrder = 0
        WantTabs = True
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object VereinbarungNotizen2: TMemo
        Left = 336
        Top = 27
        Width = 305
        Height = 177
        MaxLength = 400
        TabOrder = 1
        WantTabs = True
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
    end
    object TabFaktu: TTabSheet
      Caption = 'Faktu-Daten'
      ImageIndex = 6
      object Label54: TLabel
        Left = 11
        Top = 34
        Width = 70
        Height = 13
        Caption = 'Preiskategorie:'
      end
      object Label55: TLabel
        Left = 11
        Top = 58
        Width = 85
        Height = 13
        Caption = 'Rabatt in Prozent:'
      end
      object Label56: TLabel
        Left = 8
        Top = 155
        Width = 65
        Height = 13
        Caption = 'Skonto-Tage:'
      end
      object Label57: TLabel
        Left = 8
        Top = 177
        Width = 76
        Height = 13
        Caption = 'Skonto-Prozent:'
      end
      object Label58: TLabel
        Left = 8
        Top = 199
        Width = 57
        Height = 13
        Caption = 'Netto-Tage:'
      end
      object Label59: TLabel
        Left = 344
        Top = 13
        Width = 123
        Height = 13
        Caption = 'Umsatzsteuer-ID-Nummer:'
      end
      object Label60: TLabel
        Left = 344
        Top = 82
        Width = 39
        Height = 13
        Caption = 'Notizen:'
      end
      object Label66: TLabel
        Left = 344
        Top = 37
        Width = 80
        Height = 13
        Caption = 'Alternativer Text:'
      end
      object Label68: TLabel
        Left = 11
        Top = 10
        Width = 46
        Height = 13
        Caption = 'Vermittler:'
      end
      object Label70: TLabel
        Left = 144
        Top = 83
        Width = 166
        Height = 13
        Caption = 'Bemerkung f'#252'r Rechnungsstellung:'
      end
      object lRGeMail: TLabel
        Left = 344
        Top = 63
        Width = 47
        Height = 13
        Caption = 'RG-eMail:'
      end
      object Label71: TLabel
        Left = 144
        Top = 10
        Width = 99
        Height = 13
        Caption = 'FIBU-Ausgabe-KuNr:'
      end
      object Label77: TLabel
        Left = 8
        Top = 223
        Width = 74
        Height = 13
        Caption = 'Rechnungszeit:'
      end
      object PreisKategorie: TEdit
        Left = 98
        Top = 31
        Width = 31
        Height = 21
        AutoSize = False
        TabOrder = 1
        OnChange = PreisKategorieChange
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Rabatt: TEdit
        Left = 98
        Top = 55
        Width = 31
        Height = 21
        Hint = '|Rabatt-Vorgabe f'#252'r die Fakturierung, z.B. 10 Prozent'
        AutoSize = False
        TabOrder = 2
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object MwstKz: TCheckBox
        Left = 8
        Top = 88
        Width = 121
        Height = 17
        Hint = '|Bei Inlandskunden mu'#223' die Mehrwertsteuer berechnet werden'
        Alignment = taLeftJustify
        Caption = 'MWSt auf Rechnung'
        TabOrder = 3
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object SkontoTage: TEdit
        Left = 98
        Top = 153
        Width = 31
        Height = 19
        Hint = '|Zahlungsziel in der Fakturierung mit Skontoabzug'
        AutoSize = False
        TabOrder = 5
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object SkontoProzent: TEdit
        Left = 98
        Top = 175
        Width = 31
        Height = 19
        Hint = '|erlaubter Skontoabzug, z.B. 1% oder 2%'
        AutoSize = False
        TabOrder = 6
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object NettoTage: TEdit
        Left = 98
        Top = 197
        Width = 31
        Height = 19
        Hint = '|Zahlungsziel in der Fakturierung (ohne Skontoabzug)'
        AutoSize = False
        TabOrder = 7
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object UstIdNr: TEdit
        Left = 472
        Top = 8
        Width = 177
        Height = 21
        AutoSize = False
        MaxLength = 20
        TabOrder = 8
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object FaktuNotizen: TMemo
        Left = 344
        Top = 104
        Width = 305
        Height = 105
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -11
        Font.Name = 'MS Sans Serif'
        Font.Style = []
        MaxLength = 400
        ParentFont = False
        TabOrder = 10
        WantTabs = True
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object UstIdNrAltern: TEdit
        Left = 432
        Top = 32
        Width = 217
        Height = 21
        Hint = '|alternativer Text, der auf der Rechnung angedruckt wird'
        AutoSize = False
        MaxLength = 40
        TabOrder = 9
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Vermittler: TEdit
        Left = 80
        Top = 7
        Width = 49
        Height = 21
        AutoSize = False
        TabOrder = 0
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object FaktuNotizen2: TMemo
        Left = 144
        Top = 104
        Width = 193
        Height = 105
        MaxLength = 400
        TabOrder = 11
        WantTabs = True
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object tRGeMail: TEdit
        Left = 432
        Top = 59
        Width = 217
        Height = 21
        Hint = '|EMail-Adresse dieser Firma f'#252'r Rechnungen'
        MaxLength = 200
        TabOrder = 12
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object InterCompany1: TCheckBox
        Left = 8
        Top = 125
        Width = 121
        Height = 17
        Alignment = taLeftJustify
        Caption = 'Intercompany - Kennz.'
        TabOrder = 4
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object FibuKuNr: TEdit
        Left = 249
        Top = 7
        Width = 49
        Height = 21
        AutoSize = False
        TabOrder = 13
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object cmbRechnungszeit: TComboBox
        Left = 100
        Top = 220
        Width = 193
        Height = 21
        Style = csDropDownList
        DropDownCount = 10
        TabOrder = 14
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
        Items.Strings = (
          '0 - T'#228'glich'
          '1 - Mitte des Monats'
          '2 - Ende des Monats')
      end
      object chbRechnungUSD: TCheckBox
        Left = 8
        Top = 107
        Width = 121
        Height = 17
        Alignment = taLeftJustify
        Caption = 'Rechnung in USD'
        TabOrder = 15
      end
      object grpFixparaPreis: TJvRadioGroup
        Left = 144
        Top = 31
        Width = 185
        Height = 42
        Hint = 'Wird '#252'ber "Preiskategorie" gesetzt!'
        Caption = 'Fixpara-Preis'
        Columns = 2
        Items.Strings = (
          'Preis 1'
          'Preis 2')
        TabOrder = 16
        ReadOnly = True
      end
      object DBCheckBox1: TDBCheckBox
        Left = 8
        Top = 247
        Width = 118
        Height = 17
        Alignment = taLeftJustify
        Caption = 'Einzelfakturierung'
        DataField = 'Einzelfakturierung'
        DataSource = srcKunde
        TabOrder = 17
        ValueChecked = '1'
        ValueUnchecked = '0'
      end
    end
    object TabUAuf: TTabSheet
      Caption = 'UAuftNehmer'
      ImageIndex = 8
      object Label72: TLabel
        Left = 44
        Top = 15
        Width = 55
        Height = 13
        Caption = 'Analysenart'
      end
      object Label73: TLabel
        Left = 391
        Top = 15
        Width = 55
        Height = 13
        Caption = 'Analysenart'
      end
      object Label74: TLabel
        Left = 167
        Top = 15
        Width = 94
        Height = 13
        Caption = 'Unterauftragnehmer'
      end
      object Label75: TLabel
        Left = 515
        Top = 15
        Width = 94
        Height = 13
        Caption = 'Unterauftragnehmer'
      end
      object ComboBox1: TComboBox
        Left = 44
        Top = 47
        Width = 117
        Height = 21
        TabOrder = 0
        Text = 'Ana1'
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object ComboBox2: TComboBox
        Left = 167
        Top = 47
        Width = 153
        Height = 21
        TabOrder = 1
        Text = 'UAuf1'
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object ComboBox3: TComboBox
        Left = 44
        Top = 74
        Width = 117
        Height = 21
        TabOrder = 2
        Text = 'Ana2'
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object ComboBox4: TComboBox
        Left = 167
        Top = 74
        Width = 153
        Height = 21
        TabOrder = 3
        Text = 'UAuf2'
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object ComboBox5: TComboBox
        Left = 44
        Top = 101
        Width = 117
        Height = 21
        TabOrder = 4
        Text = 'Ana3'
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object ComboBox6: TComboBox
        Left = 167
        Top = 101
        Width = 153
        Height = 21
        TabOrder = 5
        Text = 'UAuf3'
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object ComboBox7: TComboBox
        Left = 44
        Top = 128
        Width = 117
        Height = 21
        TabOrder = 6
        Text = 'Ana4'
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object ComboBox8: TComboBox
        Left = 167
        Top = 128
        Width = 153
        Height = 21
        TabOrder = 7
        Text = 'UAuf4'
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object ComboBox9: TComboBox
        Left = 44
        Top = 155
        Width = 117
        Height = 21
        TabOrder = 8
        Text = 'Ana5'
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object ComboBox10: TComboBox
        Left = 167
        Top = 155
        Width = 153
        Height = 21
        TabOrder = 9
        Text = 'UAuf5'
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object ComboBox11: TComboBox
        Left = 515
        Top = 47
        Width = 153
        Height = 21
        TabOrder = 11
        Text = 'UAuf6'
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object ComboBox12: TComboBox
        Left = 391
        Top = 47
        Width = 118
        Height = 21
        TabOrder = 10
        Text = 'Ana6'
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object ComboBox13: TComboBox
        Left = 515
        Top = 74
        Width = 153
        Height = 21
        TabOrder = 13
        Text = 'UAuf7'
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object ComboBox14: TComboBox
        Left = 391
        Top = 74
        Width = 118
        Height = 21
        TabOrder = 12
        Text = 'Ana7'
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object ComboBox15: TComboBox
        Left = 515
        Top = 101
        Width = 153
        Height = 21
        TabOrder = 15
        Text = 'UAuf8'
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object ComboBox16: TComboBox
        Left = 391
        Top = 101
        Width = 118
        Height = 21
        TabOrder = 14
        Text = 'Ana8'
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object ComboBox17: TComboBox
        Left = 515
        Top = 128
        Width = 153
        Height = 21
        TabOrder = 17
        Text = 'UAuf9'
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object ComboBox18: TComboBox
        Left = 391
        Top = 128
        Width = 118
        Height = 21
        TabOrder = 16
        Text = 'Ana9'
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object ComboBox19: TComboBox
        Left = 515
        Top = 155
        Width = 153
        Height = 21
        TabOrder = 19
        Text = 'UAuf10'
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object ComboBox20: TComboBox
        Left = 391
        Top = 155
        Width = 118
        Height = 21
        TabOrder = 18
        Text = 'Ana10'
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
    end
    object TabSheet1: TTabSheet
      Caption = 'AI'
      ImageIndex = 9
      object JvPanel3: TJvPanel
        Left = 0
        Top = 0
        Width = 1127
        Height = 296
        Margins.Left = 10
        Margins.Top = 0
        Margins.Right = 10
        Margins.Bottom = 0
        Align = alClient
        BevelOuter = bvNone
        ParentBackground = False
        TabOrder = 0
        object pnAI: TJvPanel
          AlignWithMargins = True
          Left = 5
          Top = 0
          Width = 1122
          Height = 296
          Margins.Left = 5
          Margins.Top = 0
          Margins.Right = 0
          Margins.Bottom = 0
          Align = alClient
          AutoSize = True
          BevelOuter = bvNone
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -27
          Font.Name = 'MS Sans Serif'
          Font.Style = []
          ParentBackground = False
          ParentFont = False
          TabOrder = 0
          object pnAnalysen: TJvPanel
            AlignWithMargins = True
            Left = 0
            Top = 0
            Width = 328
            Height = 296
            Margins.Left = 0
            Margins.Top = 0
            Margins.Right = 0
            Margins.Bottom = 0
            Align = alLeft
            BevelOuter = bvNone
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -11
            Font.Name = 'MS Sans Serif'
            Font.Style = []
            ParentFont = False
            TabOrder = 0
            object JvDBNavigator1: TJvDBNavigator
              Left = 0
              Top = 252
              Width = 328
              Height = 25
              DataSource = srcAnalysenAI
              VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast]
              Align = alBottom
              Kind = dbnHorizontal
              TabOrder = 0
            end
            object pnProbe: TJvPanel
              AlignWithMargins = True
              Left = 0
              Top = 0
              Width = 328
              Height = 26
              Margins.Left = 0
              Margins.Top = 0
              Margins.Right = 0
              Margins.Bottom = 0
              Align = alTop
              BevelOuter = bvNone
              TabOrder = 1
              object Label83: TLabel
                AlignWithMargins = True
                Left = 3
                Top = 3
                Width = 322
                Height = 20
                Align = alClient
                Alignment = taCenter
                Caption = 'Analysen mit AI'
                Font.Charset = DEFAULT_CHARSET
                Font.Color = clWindowText
                Font.Height = -13
                Font.Name = 'MS Sans Serif'
                Font.Style = [fsBold]
                ParentFont = False
                ExplicitWidth = 107
                ExplicitHeight = 16
              end
            end
            object grdAnalyseAI: TJvDBUltimGrid
              Left = 0
              Top = 26
              Width = 328
              Height = 226
              Hint = 'Doppelklick '#246'ffnet Analyse'
              Align = alClient
              BorderStyle = bsNone
              DataSource = srcAnalysenAI
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -11
              Font.Name = 'MS Sans Serif'
              Font.Style = []
              Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgConfirmDelete, dgCancelOnExit, dgMultiSelect, dgTitleClick, dgTitleHotTrack]
              ParentFont = False
              ReadOnly = True
              TabOrder = 2
              TitleFont.Charset = DEFAULT_CHARSET
              TitleFont.Color = clWindowText
              TitleFont.Height = -11
              TitleFont.Name = 'MS Sans Serif'
              TitleFont.Style = [fsBold]
              OnDblClick = grdAnalyseAIDblClick
              MultiSelect = True
              BevelInner = bvNone
              SelectColumnsDialogStrings.Caption = 'Select columns'
              SelectColumnsDialogStrings.OK = '&OK'
              SelectColumnsDialogStrings.NoSelectionWarning = 'At least one column must be visible!'
              EditControls = <>
              RowsHeight = 17
              TitleRowHeight = 17
              Columns = <
                item
                  Expanded = False
                  FieldName = 'Oberbegriff'
                  Title.Caption = 'Name'
                  Width = 210
                  Visible = True
                end
                item
                  Expanded = False
                  FieldName = 'Nummer'
                  Visible = True
                end>
            end
            object stbAnalyseAI: TJvStatusBar
              Left = 0
              Top = 277
              Width = 328
              Height = 19
              Panels = <>
              SimplePanel = True
            end
          end
          object JvPanel4: TJvPanel
            AlignWithMargins = True
            Left = 328
            Top = 0
            Width = 56
            Height = 296
            Margins.Left = 0
            Margins.Top = 0
            Margins.Right = 0
            Margins.Bottom = 0
            Align = alLeft
            BevelOuter = bvNone
            TabOrder = 1
            object JvImgBtn1: TJvImgBtn
              Left = 10
              Top = 135
              Width = 37
              Height = 25
              Hint = #220'bernehmen'
              Caption = '>'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -19
              Font.Name = 'MS Sans Serif'
              Font.Style = [fsBold]
              ParentFont = False
              TabOrder = 0
              OnClick = JvImgBtn1Click
              HotTrackFont.Charset = DEFAULT_CHARSET
              HotTrackFont.Color = clWindowText
              HotTrackFont.Height = -19
              HotTrackFont.Name = 'MS Sans Serif'
              HotTrackFont.Style = []
            end
            object JvImgBtn2: TJvImgBtn
              Left = 10
              Top = 161
              Width = 37
              Height = 25
              Caption = '<'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -19
              Font.Name = 'MS Sans Serif'
              Font.Style = [fsBold]
              ParentFont = False
              TabOrder = 1
              OnClick = JvImgBtn2Click
              HotTrackFont.Charset = DEFAULT_CHARSET
              HotTrackFont.Color = clWindowText
              HotTrackFont.Height = -19
              HotTrackFont.Name = 'MS Sans Serif'
              HotTrackFont.Style = []
            end
          end
          object JvPanel5: TJvPanel
            AlignWithMargins = True
            Left = 389
            Top = 0
            Width = 733
            Height = 296
            Margins.Left = 5
            Margins.Top = 0
            Margins.Right = 0
            Margins.Bottom = 0
            Align = alClient
            BevelOuter = bvNone
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -27
            Font.Name = 'MS Sans Serif'
            Font.Style = []
            ParentFont = False
            TabOrder = 2
            object JvPanel6: TJvPanel
              AlignWithMargins = True
              Left = 0
              Top = 0
              Width = 728
              Height = 296
              Margins.Left = 0
              Margins.Top = 0
              Margins.Right = 5
              Margins.Bottom = 0
              Align = alClient
              BevelOuter = bvNone
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -13
              Font.Name = 'MS Sans Serif'
              Font.Style = []
              ParentFont = False
              TabOrder = 0
              object JvDBNavigator2: TJvDBNavigator
                Left = 0
                Top = 252
                Width = 728
                Height = 25
                DataSource = srcAnalysenWeglassen
                VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast]
                Align = alBottom
                Kind = dbnHorizontal
                TabOrder = 0
              end
              object JvPanel7: TJvPanel
                AlignWithMargins = True
                Left = 0
                Top = 0
                Width = 728
                Height = 26
                Margins.Left = 0
                Margins.Top = 0
                Margins.Right = 0
                Margins.Bottom = 0
                Align = alTop
                BevelOuter = bvNone
                TabOrder = 1
                object Label84: TLabel
                  AlignWithMargins = True
                  Left = 3
                  Top = 3
                  Width = 722
                  Height = 20
                  Align = alClient
                  Alignment = taCenter
                  Caption = 'Bei diesen Analysen AI weglassen'
                  Font.Charset = DEFAULT_CHARSET
                  Font.Color = clWindowText
                  Font.Height = -13
                  Font.Name = 'MS Sans Serif'
                  Font.Style = [fsBold]
                  ParentFont = False
                  ExplicitWidth = 239
                  ExplicitHeight = 16
                end
              end
              object grdAnalyseWeglassen: TJvDBUltimGrid
                Left = 0
                Top = 26
                Width = 728
                Height = 226
                Hint = 'Doppelklick '#246'ffnet Analyse'
                Align = alClient
                BorderStyle = bsNone
                DataSource = srcAnalysenWeglassen
                Font.Charset = DEFAULT_CHARSET
                Font.Color = clWindowText
                Font.Height = -11
                Font.Name = 'MS Sans Serif'
                Font.Style = []
                Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgConfirmDelete, dgCancelOnExit, dgMultiSelect, dgTitleClick, dgTitleHotTrack]
                ParentFont = False
                TabOrder = 2
                TitleFont.Charset = DEFAULT_CHARSET
                TitleFont.Color = clWindowText
                TitleFont.Height = -11
                TitleFont.Name = 'MS Sans Serif'
                TitleFont.Style = [fsBold]
                OnDblClick = grdAnalyseWeglassenDblClick
                AutoAppend = False
                MultiSelect = True
                BevelInner = bvNone
                SelectColumnsDialogStrings.Caption = 'Select columns'
                SelectColumnsDialogStrings.OK = '&OK'
                SelectColumnsDialogStrings.NoSelectionWarning = 'At least one column must be visible!'
                EditControls = <>
                RowsHeight = 17
                TitleRowHeight = 17
                Columns = <
                  item
                    Expanded = False
                    FieldName = 'Oberbegriff'
                    Title.Caption = 'Name'
                    Width = 210
                    Visible = True
                  end
                  item
                    Expanded = False
                    FieldName = 'AnalyseNr'
                    Title.Caption = 'Nummer'
                    Visible = True
                  end>
              end
              object stbAnalysenWeglassen: TJvStatusBar
                Left = 0
                Top = 277
                Width = 728
                Height = 19
                Panels = <>
                SimplePanel = True
              end
            end
          end
        end
      end
    end
  end
  object JvPanel1: TJvPanel
    Left = 0
    Top = 416
    Width = 1155
    Height = 69
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 1
    object gbBenutzerDatum: TGroupBox
      Left = 10
      Top = 7
      Width = 285
      Height = 54
      TabOrder = 0
      object lblErfassKuerzel: TLabel
        Left = 11
        Top = 8
        Width = 123
        Height = 13
        Caption = 'Eingabe Benutzer/Datum:'
      end
      object lblUpdateKuerzel: TLabel
        Left = 11
        Top = 31
        Width = 119
        Height = 13
        Caption = 'Update Benutzer/Datum:'
      end
      object ErfassKuerzel: TEdit
        Left = 142
        Top = 5
        Width = 133
        Height = 21
        Color = clBtnFace
        ReadOnly = True
        TabOrder = 0
      end
      object ErfassKuerzelUpdate: TEdit
        Left = 142
        Top = 28
        Width = 133
        Height = 21
        Color = clBtnFace
        ReadOnly = True
        TabOrder = 1
      end
    end
    object ErrButton: TButton
      Left = 556
      Top = 28
      Width = 75
      Height = 25
      Hint = 'nicht speichern|Datensatz nicht speichern, '#196'nderungen verwerfen'
      Caption = 'Abbrechen'
      TabOrder = 1
      OnClick = Abbruch
      OnKeyDown = MerkeKeyDown
      OnKeyPress = LInput
      OnMouseDown = ButtonMouseDown
    end
    object OkButton: TButton
      Left = 467
      Top = 28
      Width = 75
      Height = 25
      Hint = 
        'speichern und verlassen|Datensatz abspeichern und Eingabe verlas' +
        'sen'
      Caption = 'OK'
      TabOrder = 2
      OnClick = Fertig
      OnKeyDown = MerkeKeyDown
      OnKeyPress = LInput
      OnMouseDown = ButtonMouseDown
    end
    object SaveButton: TButton
      Left = 637
      Top = 28
      Width = 75
      Height = 25
      Hint = 'zwischenspeichern|Datensatz zwischendurch abspeichern'
      Caption = #220'bernehmen'
      TabOrder = 3
      OnClick = SaveButtonClick
      OnKeyDown = MerkeKeyDown
      OnKeyPress = LInput
      OnMouseDown = ButtonMouseDown
    end
  end
  object JvPanel2: TJvPanel
    Left = 0
    Top = 0
    Width = 1155
    Height = 73
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 2
    object DrButton: TSpeedButton
      Left = 687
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
    object HelpButton: TSpeedButton
      Left = 687
      Top = 8
      Width = 25
      Height = 25
      Caption = '?'
      OnClick = HelpButtonClick
    end
    object LabBez1: TLabel
      Left = 8
      Top = 11
      Width = 103
      Height = 13
      Caption = 'K'#252'rzel, Sortierbegriff : '
      FocusControl = Kuerzel
    end
    object LabBez2: TLabel
      Left = 8
      Top = 35
      Width = 80
      Height = 13
      Caption = 'Name der Firma :'
      FocusControl = Kuerzel
    end
    object lblCheckEUVAT: TLabel
      Left = 571
      Top = 46
      Width = 126
      Height = 13
      Caption = 'ACHTUNG: VAT fehlt!'
      Color = clBtnFace
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clRed
      Font.Height = -11
      Font.Name = 'MS Sans Serif'
      Font.Style = [fsBold]
      ParentColor = False
      ParentFont = False
      Visible = False
    end
    object Kuerzel: TEdit
      Left = 112
      Top = 8
      Width = 177
      Height = 21
      Hint = '|wird zur alphabetischen Suche und in '#220'bersichten benutzt'
      AutoSize = False
      MaxLength = 30
      TabOrder = 0
      OnKeyDown = MerkeKeyDown
      OnKeyPress = LInput
    end
    object Name: TEdit
      Left = 112
      Top = 30
      Width = 209
      Height = 21
      Hint = '|vollst'#228'ndiger Firmenname (z.B. APPLICA GmbH)'
      AutoSize = False
      MaxLength = 40
      TabOrder = 1
      OnKeyDown = MerkeKeyDown
      OnKeyPress = LInput
    end
  end
  object StatusZeile: TStatusBar
    Left = 0
    Top = 397
    Width = 1155
    Height = 19
    Panels = <
      item
        Width = 80
      end
      item
        Width = 550
      end
      item
        Width = 236
      end>
    SizeGrip = False
  end
  object srcKunde: TJvDataSource
    Left = 480
    Top = 8
  end
  object JvContextProvider1: TJvContextProvider
    Left = 880
    Top = 8
  end
  object qrCmp: TADOQuery
    Parameters = <>
    Left = 392
    Top = 8
  end
  object srcCmp: TJvDataSource
    DataSet = qrCmp
    Left = 328
    Top = 8
  end
  object srcAnalysenAI: TJvDataSource
    DataSet = cdsAnalyseAI
    Left = 888
    Top = 128
  end
  object srcAnalysenWeglassen: TJvDataSource
    DataSet = cdsAnalysenWeglassen
    Left = 1000
    Top = 288
  end
  object cdsAnalyseAI: TClientDataSet
    Aggregates = <>
    IndexFieldNames = 'Oberbegriff'
    Params = <>
    ProviderName = 'provAnalyseAI'
    AfterOpen = cdsAnalyseAIAfterOpen
    AfterPost = cdsAnalyseAIAfterOpen
    AfterDelete = cdsAnalyseAIAfterOpen
    Left = 840
    Top = 312
  end
  object cdsAnalysenWeglassen: TClientDataSet
    Aggregates = <>
    IndexFieldNames = 'Oberbegriff'
    Params = <>
    ProviderName = 'provAnalysenWeglassen'
    AfterOpen = cdsAnalysenWeglassenAfterOpen
    AfterPost = cdsAnalysenWeglassenAfterOpen
    AfterDelete = cdsAnalysenWeglassenAfterOpen
    Left = 792
    Top = 184
  end
  object provAnalyseAI: TDataSetProvider
    Left = 928
    Top = 208
  end
  object provAnalysenWeglassen: TDataSetProvider
    Left = 864
    Top = 216
  end
end
