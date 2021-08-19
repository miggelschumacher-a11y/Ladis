object InfoFeld: TInfoFeld
  Left = 345
  Top = 763
  BorderStyle = bsSingle
  Caption = 'Text eintragen'
  ClientHeight = 202
  ClientWidth = 479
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
    Left = 104
    Top = 173
    Width = 75
    Height = 25
    Hint = 'Text '#252'bernehmen'
    Caption = 'OK'
    Default = True
    ModalResult = 1
    TabOrder = 0
    OnClick = OkButtonClick
  end
  object ErrButton: TButton
    Left = 200
    Top = 173
    Width = 75
    Height = 25
    Hint = #196'nderungen verwerfen'
    Cancel = True
    Caption = 'Abbrechen'
    ModalResult = 3
    TabOrder = 1
    OnClick = ErrButtonClick
  end
  object Memo1: TMemo
    Left = 8
    Top = 24
    Width = 345
    Height = 145
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'MS Sans Serif'
    Font.Style = []
    ParentFont = False
    TabOrder = 2
  end
  object Button1: TButton
    Left = 360
    Top = 24
    Width = 113
    Height = 17
    Caption = 'Button1'
    TabOrder = 3
    OnClick = Button1Click
  end
  object Button2: TButton
    Left = 360
    Top = 40
    Width = 113
    Height = 17
    Caption = 'Button1'
    TabOrder = 4
    OnClick = Button1Click
  end
  object Button3: TButton
    Left = 360
    Top = 56
    Width = 113
    Height = 17
    Caption = 'Button1'
    TabOrder = 5
    OnClick = Button1Click
  end
  object Button4: TButton
    Left = 360
    Top = 72
    Width = 113
    Height = 17
    Caption = 'Button1'
    TabOrder = 6
    OnClick = Button1Click
  end
  object Button5: TButton
    Left = 360
    Top = 88
    Width = 113
    Height = 17
    Caption = 'Button1'
    TabOrder = 7
    OnClick = Button1Click
  end
  object Button6: TButton
    Left = 360
    Top = 104
    Width = 113
    Height = 17
    Caption = 'Button1'
    TabOrder = 8
    OnClick = Button1Click
  end
  object Button7: TButton
    Left = 360
    Top = 120
    Width = 113
    Height = 17
    Caption = 'Button1'
    TabOrder = 9
    OnClick = Button1Click
  end
  object Button8: TButton
    Left = 360
    Top = 136
    Width = 113
    Height = 17
    Caption = 'Button1'
    TabOrder = 10
    OnClick = Button1Click
  end
  object Button9: TButton
    Left = 360
    Top = 152
    Width = 113
    Height = 17
    Caption = 'Button1'
    TabOrder = 11
    OnClick = Button1Click
  end
  object MerkButton: TButton
    Left = 360
    Top = 173
    Width = 113
    Height = 25
    Hint = 'aktuellen Text merken'
    Caption = 'diesen Text merken'
    TabOrder = 12
    OnClick = MerkButtonClick
  end
end
