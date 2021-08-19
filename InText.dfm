object InputTextfeld: TInputTextfeld
  Left = 345
  Top = 803
  BorderStyle = bsSingle
  Caption = 'Text eintragen'
  ClientHeight = 159
  ClientWidth = 465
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
    Left = 8
    Top = 8
    Width = 160
    Height = 13
    Caption = 'Tragen Sie hier bitte den Text ein:'
  end
  object OkButton: TButton
    Left = 288
    Top = 125
    Width = 75
    Height = 25
    Hint = 'Text übernehmen'
    Caption = 'OK'
    Default = True
    ModalResult = 1
    TabOrder = 0
    OnClick = OkButtonClick
  end
  object ErrButton: TButton
    Left = 376
    Top = 125
    Width = 75
    Height = 25
    Hint = 'Änderungen verwerfen'
    Cancel = True
    Caption = 'Abbrechen'
    ModalResult = 3
    TabOrder = 1
    OnClick = ErrButtonClick
  end
  object Memo1: TMemo
    Left = 8
    Top = 24
    Width = 449
    Height = 89
    TabOrder = 2
  end
end
