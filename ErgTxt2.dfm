object ErgebnisText: TErgebnisText
  Left = 498
  Top = 493
  BorderIcons = [biSystemMenu, biMinimize, biHelp]
  BorderStyle = bsSingle
  Caption = 'Eingabe/Korrektur einer Ergebnis-Darstellung im Pr'#252'fbericht'
  ClientHeight = 444
  ClientWidth = 577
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
  object DrButton: TSpeedButton
    Left = 540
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
    OnClick = DrButtonClick
  end
  object Label1: TLabel
    Left = 8
    Top = 11
    Width = 35
    Height = 13
    Caption = 'K'#252'rzel :'
  end
  object Label2: TLabel
    Left = 8
    Top = 40
    Width = 518
    Height = 13
    Caption = 
      'Tragen Sie hier den Ergebnistext ein. Der erste Teil ist deutsch' +
      ', nach einer Leerzeile kommt der englische Teil.'
  end
  object StatusZeile: TStatusBar
    Left = 0
    Top = 425
    Width = 577
    Height = 19
    Panels = <
      item
        Width = 80
      end
      item
        Width = 440
      end
      item
        Width = 236
      end>
    SizeGrip = False
  end
  object OkButton: TButton
    Left = 320
    Top = 392
    Width = 67
    Height = 25
    Hint = 
      'speichern und verlassen|Datensatz abspeichern und Eingabe verlas' +
      'sen'
    Caption = 'OK'
    TabOrder = 1
    OnClick = Fertig
    OnKeyDown = MerkeKeyDown
    OnKeyPress = LInput
  end
  object ErrButton: TButton
    Left = 400
    Top = 392
    Width = 75
    Height = 25
    Hint = 'nicht speichern|Datensatz nicht speichern, '#196'nderungen verwerfen'
    Caption = 'Abbrechen'
    TabOrder = 2
    OnClick = Abbruch
    OnKeyDown = MerkeKeyDown
    OnKeyPress = LInput
  end
  object SaveButton: TButton
    Left = 488
    Top = 392
    Width = 75
    Height = 25
    Hint = 'zwischenspeichern|Datensatz zwischendurch abspeichern'
    Caption = #220'bernehmen'
    TabOrder = 3
    OnClick = SaveButtonClick
    OnKeyDown = MerkeKeyDown
    OnKeyPress = LInput
  end
  object Kuerzel: TEdit
    Left = 80
    Top = 8
    Width = 201
    Height = 21
    Hint = '|Kurzbezeichnung dieser Darstellung'
    AutoSize = False
    MaxLength = 40
    TabOrder = 0
    OnKeyDown = MerkeKeyDown
    OnKeyPress = LInput
  end
  object MemoText: TMemo
    Left = 8
    Top = 56
    Width = 561
    Height = 321
    OEMConvert = True
    TabOrder = 5
  end
end
