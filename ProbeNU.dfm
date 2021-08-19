object ProbeNuEingabe: TProbeNuEingabe
  Left = 353
  Top = 289
  BorderStyle = bsSingle
  Caption = 'Nachuntersuchung eintragen'
  ClientHeight = 205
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
  object PerLabel: TLabel
    Left = 8
    Top = 40
    Width = 75
    Height = 13
    Caption = 'angefordert per:'
  end
  object Label1: TLabel
    Left = 8
    Top = 8
    Width = 141
    Height = 13
    Caption = 'Nachuntersuchung zu PI'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clMaroon
    Font.Height = -11
    Font.Name = 'MS Sans Serif'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object AmLabel: TLabel
    Left = 8
    Top = 72
    Width = 74
    Height = 13
    Caption = 'angefordert am:'
  end
  object TerminDatLabel: TLabel
    Left = 8
    Top = 104
    Width = 75
    Height = 13
    Caption = 'Termin - Datum:'
  end
  object TerminZeitLabel: TLabel
    Left = 8
    Top = 128
    Width = 62
    Height = 13
    Caption = 'Termin - Zeit:'
  end
  object AngefordertPer: TComboBox
    Left = 104
    Top = 37
    Width = 185
    Height = 21
    Style = csDropDownList
    ItemHeight = 13
    TabOrder = 0
    OnKeyDown = MerkeKeyDown
    OnKeyPress = LInput
  end
  object OkButton: TButton
    Left = 64
    Top = 165
    Width = 75
    Height = 25
    Hint = 'mit getroffener Auswahl weitermachen'
    Caption = 'OK'
    TabOrder = 1
    OnClick = OkButtonClick
    OnKeyDown = MerkeKeyDown
    OnKeyPress = LInput
  end
  object ErrButton: TButton
    Left = 178
    Top = 165
    Width = 75
    Height = 25
    Hint = 'Auswahl verwerfen, Vorgabe übernehmen'
    Cancel = True
    Caption = 'Abbrechen'
    TabOrder = 2
    OnClick = ErrButtonClick
    OnKeyDown = MerkeKeyDown
    OnKeyPress = LInput
  end
  object AngefordertAm: TEdit
    Left = 104
    Top = 68
    Width = 81
    Height = 21
    TabOrder = 3
    OnExit = AngefordertAmExit
    OnKeyDown = MerkeKeyDown
    OnKeyPress = LInput
  end
  object TerminDat: TEdit
    Left = 104
    Top = 100
    Width = 81
    Height = 21
    TabOrder = 4
    OnExit = AngefordertAmExit
    OnKeyDown = MerkeKeyDown
    OnKeyPress = LInput
  end
  object TerminZeit: TEdit
    Left = 104
    Top = 124
    Width = 81
    Height = 21
    TabOrder = 5
    OnKeyDown = MerkeKeyDown
    OnKeyPress = LInput
  end
end
