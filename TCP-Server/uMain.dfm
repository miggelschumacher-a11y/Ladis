object MainForm: TMainForm
  Left = 0
  Top = 0
  Caption = 'TCP/IP-Server'
  ClientHeight = 492
  ClientWidth = 1041
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  OnCreate = FormCreate
  PixelsPerInch = 96
  TextHeight = 13
  object pnProbe: TJvPanel
    AlignWithMargins = True
    Left = 10
    Top = 0
    Width = 1021
    Height = 482
    Margins.Left = 10
    Margins.Top = 0
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object StatusBar: TJvStatusBar
      Left = 0
      Top = 463
      Width = 1021
      Height = 19
      Panels = <
        item
          Width = 100
        end
        item
          Width = 80
        end>
    end
    object Memo1: TMemo
      Left = 0
      Top = 0
      Width = 1021
      Height = 463
      Align = alClient
      Lines.Strings = (
        'Memo1')
      ReadOnly = True
      TabOrder = 1
      ExplicitLeft = 176
      ExplicitTop = 200
      ExplicitWidth = 185
      ExplicitHeight = 89
    end
  end
end
