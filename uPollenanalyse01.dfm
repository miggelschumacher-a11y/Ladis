object Pollenanalyse01: TPollenanalyse01
  Left = 0
  Top = 0
  Caption = 'Pollenanalyse'
  ClientHeight = 179
  ClientWidth = 510
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object Panel1: TPanel
    AlignWithMargins = True
    Left = 10
    Top = 0
    Width = 490
    Height = 169
    Margins.Left = 10
    Margins.Top = 0
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object Panel2: TPanel
      Left = 0
      Top = 138
      Width = 490
      Height = 31
      Align = alBottom
      BevelOuter = bvNone
      TabOrder = 0
      object BitBtn2: TBitBtn
        Left = 248
        Top = 4
        Width = 89
        Height = 24
        Kind = bkAbort
        NumGlyphs = 2
        TabOrder = 0
      end
      object btnOk: TBitBtn
        Left = 153
        Top = 4
        Width = 89
        Height = 24
        Kind = bkOK
        NumGlyphs = 2
        TabOrder = 1
        OnClick = btnOkClick
      end
    end
    object Panel3: TPanel
      Left = 0
      Top = 0
      Width = 490
      Height = 63
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 1
      object Label1: TLabel
        Left = 0
        Top = 35
        Width = 65
        Height = 13
        Caption = 'Pollenanalyse'
      end
      object lbInfo01: TLabel
        AlignWithMargins = True
        Left = 3
        Top = 3
        Width = 3
        Height = 13
        Align = alTop
        Alignment = taCenter
      end
      object btnPoaOrdner: TButton
        Left = 372
        Top = 32
        Width = 22
        Height = 22
        Caption = '...'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -16
        Font.Name = 'Tahoma'
        Font.Style = [fsBold]
        ParentFont = False
        TabOrder = 0
        OnClick = btnPoaOrdnerClick
      end
      object edPoaPfad: TEdit
        Left = 70
        Top = 32
        Width = 299
        Height = 21
        TabOrder = 1
      end
    end
    object ListBox1: TListBox
      AlignWithMargins = True
      Left = 3
      Top = 66
      Width = 484
      Height = 69
      Hint = 'Doppelklick '#246'ffnet PDF'
      Align = alClient
      ItemHeight = 13
      ParentShowHint = False
      ShowHint = True
      TabOrder = 2
      OnDblClick = ListBox1DblClick
    end
  end
end
