object BelegNachdruck: TBelegNachdruck
  Left = 0
  Top = 0
  Caption = 'Belege nachdrucken'
  ClientHeight = 271
  ClientWidth = 410
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  PixelsPerInch = 96
  TextHeight = 13
  object LblVonBelgNr: TLabel
    Left = 24
    Top = 56
    Width = 65
    Height = 13
    Caption = 'Von Belegnr.:'
  end
  object lblBisBelegNr: TLabel
    Left = 24
    Top = 104
    Width = 60
    Height = 13
    Caption = 'Bis Belegnr.:'
  end
  object txtVonBelegNr: TEdit
    Left = 103
    Top = 53
    Width = 121
    Height = 21
    TabOrder = 0
  end
  object txtBisBelegNr: TEdit
    Left = 103
    Top = 101
    Width = 121
    Height = 21
    TabOrder = 1
  end
  object btnNachdrucken: TButton
    Left = 192
    Top = 224
    Width = 89
    Height = 25
    Caption = '&Nachdrucken'
    TabOrder = 2
    OnClick = btnNachdruckenClick
  end
  object btnAbbrechen: TButton
    Left = 303
    Top = 224
    Width = 89
    Height = 25
    Caption = '&Abbrechen'
    TabOrder = 3
    OnClick = btnAbbrechenClick
  end
  object Belegart: TRadioGroup
    Left = 24
    Top = 144
    Width = 368
    Height = 57
    Caption = 'Belegart'
    ItemIndex = 0
    Items.Strings = (
      'Probengegleitschein'
      'Pr'#252'fauftrag')
    TabOrder = 4
    TabStop = True
    WordWrap = True
  end
end
