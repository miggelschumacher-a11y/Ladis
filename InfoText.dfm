object InfoTextanzeige: TInfoTextanzeige
  Left = 725
  Top = 663
  BorderIcons = []
  BorderStyle = bsToolWindow
  Caption = 'Bitte warten...'
  ClientHeight = 124
  ClientWidth = 475
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  OnClose = FormClose
  OnCreate = FormCreate
  PixelsPerInch = 96
  TextHeight = 13
  object pnAbbruch: TPanel
    Left = 0
    Top = 86
    Width = 475
    Height = 38
    Align = alBottom
    BevelOuter = bvNone
    Constraints.MinHeight = 38
    TabOrder = 0
    Visible = False
    object btnAbbruch: TButton
      Left = 200
      Top = 5
      Width = 75
      Height = 25
      Caption = 'Abbruch'
      TabOrder = 0
    end
  end
  object JvPanel1: TJvPanel
    Left = 0
    Top = 26
    Width = 475
    Height = 37
    Align = alClient
    BevelOuter = bvNone
    Constraints.MinHeight = 37
    TabOrder = 1
    object ProgressBar: TProgressBar
      AlignWithMargins = True
      Left = 10
      Top = 5
      Width = 455
      Height = 20
      Margins.Left = 10
      Margins.Top = 5
      Margins.Right = 10
      Margins.Bottom = 5
      Align = alTop
      TabOrder = 0
    end
  end
  object JvPanel2: TJvPanel
    Left = 0
    Top = 0
    Width = 475
    Height = 26
    Align = alTop
    BevelOuter = bvNone
    Constraints.MinHeight = 26
    TabOrder = 2
    object ObenText: TStaticText
      AlignWithMargins = True
      Left = 10
      Top = 9
      Width = 455
      Height = 17
      Margins.Left = 10
      Margins.Top = 10
      Margins.Right = 10
      Margins.Bottom = 0
      Align = alBottom
      AutoSize = False
      Caption = 'Das Verzeichnis wird geladen ... bitte etwas Geduld !'
      TabOrder = 0
    end
  end
  object JvPanel3: TJvPanel
    Left = 0
    Top = 63
    Width = 475
    Height = 23
    Align = alBottom
    BevelOuter = bvNone
    Constraints.MinHeight = 23
    TabOrder = 3
    object Info: TLabel
      AlignWithMargins = True
      Left = 10
      Top = 0
      Width = 455
      Height = 13
      Margins.Left = 10
      Margins.Top = 0
      Margins.Right = 10
      Margins.Bottom = 10
      Align = alBottom
      Caption = 'zur Info'
      ExplicitWidth = 35
    end
  end
end
