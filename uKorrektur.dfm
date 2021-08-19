object Korrektur: TKorrektur
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu]
  BorderStyle = bsSingle
  Caption = 'Korrektur'
  ClientHeight = 317
  ClientWidth = 332
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object Panel1: TPanel
    AlignWithMargins = True
    Left = 10
    Top = 10
    Width = 312
    Height = 307
    Margins.Left = 10
    Margins.Top = 10
    Margins.Right = 10
    Margins.Bottom = 0
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    ExplicitWidth = 323
    ExplicitHeight = 319
    object lbPI: TLabel
      Left = 0
      Top = 0
      Width = 33
      Height = 19
      Caption = 'lbPI'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -16
      Font.Name = 'Tahoma'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lbAnalyse: TLabel
      Left = 0
      Top = 136
      Width = 79
      Height = 19
      Caption = 'lbAnalyse'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -16
      Font.Name = 'Tahoma'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object BitBtn1: TBitBtn
      Left = 159
      Top = 272
      Width = 90
      Height = 25
      Kind = bkCancel
      NumGlyphs = 2
      TabOrder = 0
    end
    object BitBtn2: TBitBtn
      Left = 63
      Top = 272
      Width = 90
      Height = 25
      Kind = bkOK
      NumGlyphs = 2
      TabOrder = 1
      OnClick = BitBtn2Click
    end
    object grpStatus: TRadioGroup
      Left = 0
      Top = 20
      Width = 312
      Height = 61
      Caption = 'Status'
      Columns = 2
      Items.Strings = (
        'offen'
        'erfasst'
        'fertig'
        'abgeschlossen')
      TabOrder = 2
    end
    object grpErgebnis: TRadioGroup
      Left = 0
      Top = 156
      Width = 152
      Height = 105
      Caption = 'Ergebnis'
      Items.Strings = (
        'offen'
        'ok'
        'bestanden'
        'nicht ok')
      TabOrder = 3
    end
    object chbOriginal: TCheckBox
      Left = 6
      Top = 92
      Width = 315
      Height = 17
      Caption = 'Probe nach Korrektur wieder auf Origrinal-Zustand setzen'
      Checked = True
      State = cbChecked
      TabOrder = 4
    end
    object grpAnalyseStatus: TRadioGroup
      Left = 161
      Top = 156
      Width = 152
      Height = 105
      Caption = 'Analyse-Status'
      Items.Strings = (
        'offen'
        'erfasst'
        'fertig'
        'deaktiviert')
      TabOrder = 5
    end
  end
end
