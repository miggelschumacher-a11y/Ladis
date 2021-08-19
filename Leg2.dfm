object LegEin: TLegEin
  Left = 348
  Top = 438
  HelpContext = 322
  BorderIcons = [biSystemMenu, biMinimize, biHelp]
  BorderStyle = bsSingle
  Caption = 'Eingabe eines Mitarbeiters'
  ClientHeight = 330
  ClientWidth = 593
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
  OnDeactivate = FormDeactivate
  OnKeyDown = MerkeKeyDown
  OnKeyPress = LInput
  PixelsPerInch = 96
  TextHeight = 13
  object LabBez1: TLabel
    Left = 264
    Top = 11
    Width = 35
    Height = 13
    Caption = 'K'#252'rzel :'
    FocusControl = Kuerzel
  end
  object DrButton: TSpeedButton
    Left = 556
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
  object LabBez2: TLabel
    Left = 8
    Top = 11
    Width = 53
    Height = 13
    Caption = 'Kurzname :'
  end
  object TabPage: TPageControl
    Left = 8
    Top = 39
    Width = 577
    Height = 232
    ActivePage = tabOrdner
    TabOrder = 2
    object TabAdresse: TTabSheet
      Caption = 'Adresse'
      object Label1: TLabel
        Left = 8
        Top = 35
        Width = 57
        Height = 13
        Caption = 'Stra'#223'e, Nr. :'
      end
      object Label3: TLabel
        Left = 8
        Top = 99
        Width = 85
        Height = 13
        Caption = 'Telefon zuhause :'
      end
      object Label13: TLabel
        Left = 7
        Top = 59
        Width = 23
        Height = 13
        Caption = 'PLZ:'
      end
      object Label12: TLabel
        Left = 77
        Top = 59
        Width = 17
        Height = 13
        Caption = 'Ort:'
      end
      object KundenImage1: TImage
        Left = 368
        Top = 72
        Width = 97
        Height = 97
        Transparent = True
        OnDblClick = FotoLabelDblClick
      end
      object FotoLabel: TLabel
        Left = 407
        Top = 114
        Width = 21
        Height = 13
        Caption = 'Foto'
        OnDblClick = FotoLabelDblClick
      end
      object Label16: TLabel
        Left = 8
        Top = 123
        Width = 67
        Height = 13
        Caption = 'Handy/Mobil :'
      end
      object Label17: TLabel
        Left = 8
        Top = 147
        Width = 41
        Height = 13
        Caption = 'Telefax :'
      end
      object Label18: TLabel
        Left = 8
        Top = 171
        Width = 72
        Height = 13
        Caption = 'eMail-Adresse :'
      end
      object Label4: TLabel
        Left = 8
        Top = 11
        Width = 58
        Height = 13
        Caption = 'Nachname :'
      end
      object Label5: TLabel
        Left = 272
        Top = 11
        Width = 48
        Height = 13
        Caption = 'Vorname :'
      end
      object Strasse: TEdit
        Left = 96
        Top = 32
        Width = 209
        Height = 21
        MaxLength = 40
        TabOrder = 2
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Ort: TEdit
        Left = 96
        Top = 56
        Width = 209
        Height = 21
        MaxLength = 40
        TabOrder = 4
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Telefon: TEdit
        Left = 96
        Top = 96
        Width = 161
        Height = 21
        MaxLength = 20
        TabOrder = 5
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object PLZ: TEdit
        Left = 32
        Top = 56
        Width = 40
        Height = 21
        MaxLength = 10
        TabOrder = 3
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Handy: TEdit
        Left = 96
        Top = 120
        Width = 161
        Height = 21
        MaxLength = 20
        TabOrder = 6
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Telefax: TEdit
        Left = 96
        Top = 144
        Width = 193
        Height = 21
        MaxLength = 20
        TabOrder = 7
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Email: TEdit
        Left = 96
        Top = 168
        Width = 193
        Height = 21
        MaxLength = 60
        TabOrder = 8
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Nachname: TEdit
        Left = 96
        Top = 8
        Width = 161
        Height = 21
        MaxLength = 40
        TabOrder = 0
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Vorname: TEdit
        Left = 328
        Top = 8
        Width = 145
        Height = 21
        MaxLength = 40
        TabOrder = 1
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
    end
    object TabBemerk: TTabSheet
      Caption = 'Sonstiges'
      ImageIndex = 3
      object Label24: TLabel
        Left = 336
        Top = 9
        Width = 35
        Height = 13
        Caption = 'Eintritt :'
      end
      object Label25: TLabel
        Left = 456
        Top = 9
        Width = 38
        Height = 13
        Caption = 'Austritt :'
      end
      object Label26: TLabel
        Left = 8
        Top = 9
        Width = 136
        Height = 13
        Caption = 'zugeh'#246'rige Personalnummer:'
      end
      object Label29: TLabel
        Left = 8
        Top = 31
        Width = 47
        Height = 13
        Caption = 'Selektion:'
      end
      object Label45: TLabel
        Left = 8
        Top = 161
        Width = 24
        Height = 13
        Caption = 'Foto:'
      end
      object Bevel2: TBevel
        Left = 320
        Top = 0
        Width = 9
        Height = 201
        Shape = bsLeftLine
        Style = bsRaised
      end
      object Label8: TLabel
        Left = 336
        Top = 56
        Width = 69
        Height = 13
        Caption = 'Bemerkungen:'
      end
      object Label6: TLabel
        Left = 8
        Top = 121
        Width = 112
        Height = 13
        Caption = 'Unterschriften-Bilddatei:'
      end
      object Label7: TLabel
        Left = 8
        Top = 80
        Width = 44
        Height = 13
        Caption = 'T'#228'tigkeit:'
      end
      object Eintritt: TEdit
        Left = 336
        Top = 24
        Width = 81
        Height = 21
        Hint = '|kann zur Einschr'#228'nkung der Anwendungsf'#228'higkeit genutzt werden'
        AutoSize = False
        TabOrder = 6
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Austritt: TEdit
        Left = 456
        Top = 24
        Width = 81
        Height = 21
        Hint = '|kann zur Einschr'#228'nkung der Anwendungsf'#228'higkeit genutzt werden'
        AutoSize = False
        TabOrder = 7
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object FirmenPersonalnummer: TEdit
        Left = 152
        Top = 5
        Width = 89
        Height = 21
        Hint = 
          '|die firmenweite Personalnummer hinterlegen, z.B. aus Lohnprogra' +
          'mm'
        AutoSize = False
        TabOrder = 0
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Selektion: TEdit
        Left = 152
        Top = 28
        Width = 89
        Height = 21
        Hint = '|f'#252'r selektierte Kundenlisten'
        AutoSize = False
        TabOrder = 1
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object PersonalFoto: TEdit
        Left = 8
        Top = 174
        Width = 281
        Height = 21
        Hint = '|Dateiname der Bilddatei'
        AutoSize = False
        TabOrder = 5
        OnDblClick = FotoLabelDblClick
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Bemerkung: TMemo
        Left = 336
        Top = 72
        Width = 201
        Height = 125
        TabOrder = 8
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Laborleiter: TCheckBox
        Left = 8
        Top = 54
        Width = 157
        Height = 17
        Hint = '|z.B. Laborleiter, darf die Pr'#252'fberichte unterschreiben'
        Alignment = taLeftJustify
        Caption = 'Unterschriftberechtigung'
        TabOrder = 2
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object UnterschriftBild: TEdit
        Left = 8
        Top = 134
        Width = 281
        Height = 21
        Hint = '|Dateiname der Unterschriften-Bilddatei'
        AutoSize = False
        TabOrder = 4
        OnDblClick = UnterschriftBildDblClick
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object FunktionD: TEdit
        Left = 64
        Top = 74
        Width = 249
        Height = 21
        Hint = '|f'#252'r selektierte Kundenlisten'
        AutoSize = False
        MaxLength = 60
        TabOrder = 3
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object FunktionE: TEdit
        Left = 64
        Top = 97
        Width = 249
        Height = 21
        Hint = '|T'#228'tigkeit, Unterschrift bei Angeboten und in Pr'#252'fberichten'
        AutoSize = False
        MaxLength = 60
        TabOrder = 9
        OnKeyDown = MerkeKeyDown
        OnKeyPress = LInput
      end
      object Laborant: TCheckBox
        Left = 216
        Top = 55
        Width = 73
        Height = 17
        Alignment = taLeftJustify
        Caption = 'Laborant'
        TabOrder = 10
      end
    end
    object TabSheet1: TTabSheet
      Caption = 'Zugriffsberechtigungen'
      ImageIndex = 2
      object Label2: TLabel
        Left = 8
        Top = 8
        Width = 328
        Height = 13
        Caption = 
          'Mit dieser Tabelle steuern Sie die Zugriffsm'#246'glichkeiten im Prog' +
          'ramm :'
      end
      object SpeedButton1: TSpeedButton
        Left = 416
        Top = 40
        Width = 49
        Height = 21
        Caption = 'alle ja'
        OnClick = SpeedButton1Click
      end
      object SpeedButton2: TSpeedButton
        Left = 416
        Top = 64
        Width = 49
        Height = 21
        Caption = 'alle nein'
        OnClick = SpeedButton2Click
      end
      object PrgZugriff: TCheckListBox
        Left = 8
        Top = 24
        Width = 377
        Height = 177
        ItemHeight = 13
        TabOrder = 0
      end
    end
    object tabOrdner: TTabSheet
      Caption = 'Ordner'
      ImageIndex = 3
      object Panel1: TPanel
        Left = 0
        Top = 0
        Width = 569
        Height = 204
        Align = alClient
        BevelOuter = bvNone
        TabOrder = 0
        object Label10: TLabel
          Left = 14
          Top = 14
          Width = 51
          Height = 13
          Caption = 'Pr'#252'fbericht'
        end
        object DBEdit2: TDBEdit
          Left = 96
          Top = 11
          Width = 383
          Height = 21
          Hint = 'Ablagepfad f'#252'r Pr'#252'fbericht-PDF'
          DataField = 'PB_PFAD'
          DataSource = srcMitarbeiterordner
          TabOrder = 0
        end
        object Button1: TButton
          Left = 481
          Top = 11
          Width = 27
          Height = 23
          Caption = '...'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -16
          Font.Name = 'MS Sans Serif'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 1
          OnClick = Button1Click
        end
      end
    end
  end
  object Kuerzel: TEdit
    Left = 304
    Top = 8
    Width = 41
    Height = 21
    Hint = '|2-4 - stelliges K'#252'rzel f'#252'r Listen'
    AutoSize = False
    MaxLength = 4
    TabOrder = 1
    OnKeyDown = MerkeKeyDown
    OnKeyPress = LInput
  end
  object StatusZeile: TStatusBar
    Left = 0
    Top = 311
    Width = 593
    Height = 19
    Panels = <
      item
        Width = 80
      end
      item
        Width = 370
      end
      item
        Width = 50
      end>
    SizeGrip = False
  end
  object OkButton: TButton
    Left = 328
    Top = 280
    Width = 75
    Height = 25
    Hint = 
      'speichern und verlassen|Datensatz abspeichern und Eingabe verlas' +
      'sen'
    Caption = 'OK'
    TabOrder = 3
    OnClick = Fertig
    OnKeyDown = MerkeKeyDown
    OnKeyPress = LInput
    OnMouseDown = ButtonMouseDown
  end
  object ErrButton: TButton
    Left = 416
    Top = 280
    Width = 75
    Height = 25
    Hint = 'nicht speichern|Datensatz nicht speichern, '#196'nderungen verwerfen'
    Caption = 'Abbrechen'
    TabOrder = 4
    OnClick = Abbruch
    OnKeyDown = MerkeKeyDown
    OnKeyPress = LInput
    OnMouseDown = ButtonMouseDown
  end
  object SaveButton: TButton
    Left = 510
    Top = 280
    Width = 75
    Height = 25
    Hint = 'zwischenspeichern|Datensatz zwischendurch abspeichern'
    Caption = #220'bernehmen'
    TabOrder = 5
    OnClick = SaveButtonClick
    OnKeyDown = MerkeKeyDown
    OnKeyPress = LInput
    OnMouseDown = ButtonMouseDown
  end
  object KurzName: TEdit
    Left = 64
    Top = 8
    Width = 145
    Height = 21
    Hint = '|Vorname f'#252'r die Suche in der Filiale'
    AutoSize = False
    MaxLength = 40
    TabOrder = 0
    OnKeyDown = MerkeKeyDown
    OnKeyPress = LInput
  end
  object KennwortButton: TButton
    Left = 8
    Top = 279
    Width = 129
    Height = 25
    Caption = 'Kennwort hinterlegen'
    TabOrder = 7
    OnClick = KennwortButtonClick
  end
  object AnschreibenButton: TButton
    Left = 440
    Top = 8
    Width = 89
    Height = 25
    Caption = 'Anschreiben'
    TabOrder = 8
    OnClick = AnschreibenButtonClick
  end
  object KennwortNeuButton: TButton
    Left = 152
    Top = 280
    Width = 121
    Height = 25
    Caption = 'Kennwort w'#252'rfeln'
    TabOrder = 9
    OnClick = KennwortNeuButtonClick
  end
  object OpenPictureDialog1: TOpenPictureDialog
    Filter = 
      'Alle (*.gif;*.png;*.jpg;*.jpeg;*.bmp;*.tif;*.tiff;*.ico;*.emf;*.' +
      'wmf)|*.gif;*.png;*.jpg;*.jpeg;*.bmp;*.tif;*.tiff;*.ico;*.emf;*.w' +
      'mf|GIF-Bild (*.gif)|*.gif|Portable Network Graphics (*.png)|*.pn' +
      'g|JPEG-Grafikdatei (*.jpg)|*.jpg|JPEG-Grafikdatei (*.jpeg)|*.jpe' +
      'g|Bitmaps (*.bmp)|*.bmp|TIFF-Grafiken (*.tif)|*.tif|TIFF-Grafike' +
      'n (*.tiff)|*.tiff|Symbole (*.ico)|*.ico|Erweiterte Metadateien (' +
      '*.emf)|*.emf|Metadateien (*.wmf)|*.wmf'
    Left = 24
    Top = 304
  end
  object srcMitarbeiterordner: TDataSource
    Left = 352
    Top = 65488
  end
end
