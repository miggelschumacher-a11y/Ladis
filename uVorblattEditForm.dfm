object VorblattEditForm: TVorblattEditForm
  Left = 0
  Top = 0
  Caption = 'Vorblatt'
  ClientHeight = 498
  ClientWidth = 772
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  OnCreate = FormCreate
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object JvPanel1: TJvPanel
    AlignWithMargins = True
    Left = 10
    Top = 0
    Width = 752
    Height = 488
    Margins.Left = 10
    Margins.Top = 0
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    ExplicitLeft = 288
    ExplicitTop = 176
    ExplicitWidth = 185
    ExplicitHeight = 41
    object pnBottom: TJvPanel
      Left = 0
      Top = 432
      Width = 752
      Height = 56
      Margins.Left = 10
      Margins.Top = 0
      Margins.Right = 10
      Margins.Bottom = 10
      Align = alBottom
      BevelOuter = bvNone
      TabOrder = 0
    end
    object pnTop: TJvPanel
      Left = 0
      Top = 0
      Width = 752
      Height = 193
      Margins.Left = 10
      Margins.Top = 0
      Margins.Right = 10
      Margins.Bottom = 10
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 1
      object lbVorblatt: TLabel
        Left = 0
        Top = 16
        Width = 38
        Height = 13
        Caption = 'Vorblatt'
      end
      object Label1: TLabel
        Left = 292
        Top = 16
        Width = 46
        Height = 13
        Caption = 'Kategorie'
      end
      object JvSpeedButton1: TJvSpeedButton
        Left = 234
        Top = 11
        Width = 25
        Height = 25
      end
      object cmbKategorie: TJvComboBox
        Left = 344
        Top = 13
        Width = 145
        Height = 21
        Style = csDropDownList
        TabOrder = 0
      end
      object edVorblattname: TJvEdit
        Left = 44
        Top = 13
        Width = 189
        Height = 21
        TabOrder = 1
      end
    end
    object pnMiddle: TJvPanel
      Left = 0
      Top = 193
      Width = 752
      Height = 239
      Margins.Left = 10
      Margins.Top = 0
      Margins.Right = 10
      Margins.Bottom = 10
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 2
      ExplicitTop = 432
      ExplicitHeight = 56
    end
  end
  object dlgOpen: TOpenDialog
    Left = 152
    Top = 232
  end
end
