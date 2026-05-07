object Form1: TForm1
  Left = 0
  Top = 0
  Caption = 'Form1'
  ClientHeight = 655
  ClientWidth = 1166
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  TextHeight = 15
  object JvPanel1: TJvPanel
    Left = 0
    Top = 0
    Width = 1166
    Height = 655
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object JvPanel2: TJvPanel
      Left = 0
      Top = 575
      Width = 1166
      Height = 80
      Align = alBottom
      BevelOuter = bvNone
      TabOrder = 0
      object Button1: TButton
        Left = 1000
        Top = 32
        Width = 75
        Height = 25
        Caption = 'Start'
        TabOrder = 0
        OnClick = Button1Click
      end
      object RadioGroup1: TRadioGroup
        Left = 12
        Top = 1
        Width = 757
        Height = 59
        Caption = 'RadioGroup1'
        Columns = 3
        ItemIndex = 2
        Items.Strings = (
          'Select'
          'Insert'
          'Delphi-Update'
          'SP-Update-Parameter'
          'SP - Parameter')
        TabOrder = 1
      end
      object edVorgabe: TEdit
        Left = 792
        Top = 32
        Width = 193
        Height = 23
        TabOrder = 2
      end
    end
    object JvPanel3: TJvPanel
      Left = 0
      Top = 0
      Width = 481
      Height = 575
      Align = alLeft
      BevelOuter = bvNone
      TabOrder = 1
      object Input: TJvMemo
        AlignWithMargins = True
        Left = 3
        Top = 3
        Width = 475
        Height = 569
        Align = alClient
        TabOrder = 0
      end
    end
    object JvPanel4: TJvPanel
      Left = 481
      Top = 0
      Width = 685
      Height = 575
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 2
      object Output: TJvMemo
        AlignWithMargins = True
        Left = 3
        Top = 3
        Width = 679
        Height = 569
        Align = alClient
        TabOrder = 0
      end
    end
  end
end
