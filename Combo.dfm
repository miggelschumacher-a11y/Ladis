object ComboAuswahl: TComboAuswahl
  Left = 357
  Top = 605
  BorderStyle = bsSingle
  Caption = 'Auswahl treffen'
  ClientHeight = 118
  ClientWidth = 309
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = False
  OnClose = FormClose
  OnCreate = FormCreate
  PixelsPerInch = 96
  TextHeight = 13
  object InfoLabel: TLabel
    Left = 24
    Top = 16
    Width = 260
    Height = 13
    Caption = 'Treffen Sie eine Auswahl aus folgenden Möglichkeiten:'
  end
  object ComboBox: TComboBox
    Left = 24
    Top = 40
    Width = 265
    Height = 21
    Style = csDropDownList
    ItemHeight = 13
    TabOrder = 0
  end
  object OkButton: TButton
    Left = 64
    Top = 77
    Width = 75
    Height = 25
    Hint = 'mit getroffener Auswahl weitermachen'
    Caption = 'OK'
    Default = True
    TabOrder = 1
    OnClick = OkButtonClick
  end
  object ErrButton: TButton
    Left = 178
    Top = 77
    Width = 75
    Height = 25
    Hint = 'Auswahl verwerfen, Vorgabe übernehmen'
    Cancel = True
    Caption = 'Abbrechen'
    TabOrder = 2
    OnClick = ErrButtonClick
  end
end
