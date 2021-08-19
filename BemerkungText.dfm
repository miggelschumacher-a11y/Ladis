object BemerkungTextForm: TBemerkungTextForm
  Left = 0
  Top = 0
  Caption = 'Bemerkung'
  ClientHeight = 224
  ClientWidth = 314
  Color = clBtnFace
  Constraints.MinHeight = 224
  Constraints.MinWidth = 314
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  OnActivate = FormActivate
  OnClose = FormClose
  OnCreate = FormCreate
  DesignSize = (
    314
    224)
  PixelsPerInch = 96
  TextHeight = 13
  object InfoLabel: TLabel
    Left = 8
    Top = 8
    Width = 141
    Height = 13
    Caption = 'Bemerkung nur f'#252'r PB-Wesen'
  end
  object TextFeld: TMemo
    Left = 8
    Top = 32
    Width = 297
    Height = 161
    Anchors = [akLeft, akTop, akRight, akBottom]
    ScrollBars = ssVertical
    TabOrder = 0
  end
  object OkButton: TButton
    Left = 120
    Top = 199
    Width = 75
    Height = 25
    Anchors = [akBottom]
    Cancel = True
    Caption = '&OK'
    Default = True
    TabOrder = 1
    OnClick = OkButtonClick
  end
  object cbBlockieren: TCheckBox
    Left = 8
    Top = 199
    Width = 65
    Height = 17
    Anchors = [akLeft, akBottom]
    Caption = 'Blockieren'
    TabOrder = 2
    OnClick = cbBlockierenClick
  end
end
