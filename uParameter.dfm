object Parameter: TParameter
  Left = 0
  Top = 0
  Caption = 'Parameter'
  ClientHeight = 505
  ClientWidth = 965
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poDesktopCenter
  OnClose = FormClose
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object Panel1: TPanel
    AlignWithMargins = True
    Left = 10
    Top = 0
    Width = 945
    Height = 495
    Margins.Left = 10
    Margins.Top = 0
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object Splitter1: TSplitter
      Left = 0
      Top = 244
      Width = 945
      Height = 3
      Cursor = crVSplit
      Align = alBottom
      ExplicitLeft = 24
      ExplicitTop = 132
    end
    object Panel2: TPanel
      Left = 0
      Top = 0
      Width = 945
      Height = 31
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 0
      ExplicitLeft = 3
      ExplicitTop = -3
      object Label1: TLabel
        Left = 7
        Top = 10
        Width = 77
        Height = 13
        Caption = 'Filter Parameter'
      end
      object lbInfo: TLabel
        Left = 433
        Top = 8
        Width = 5
        Height = 19
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -16
        Font.Name = 'Tahoma'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object edSuche: TEdit
        Left = 90
        Top = 5
        Width = 212
        Height = 21
        TabOrder = 0
        OnChange = edSucheChange
      end
      object btnOk: TButton
        Left = 352
        Top = 4
        Width = 75
        Height = 25
        Caption = 'Ok'
        TabOrder = 1
      end
    end
    object grdPara: TDBGrid
      AlignWithMargins = True
      Left = 3
      Top = 34
      Width = 939
      Height = 207
      Align = alClient
      BorderStyle = bsNone
      Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgConfirmDelete, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
      TabOrder = 1
      TitleFont.Charset = DEFAULT_CHARSET
      TitleFont.Color = clWindowText
      TitleFont.Height = -11
      TitleFont.Name = 'Tahoma'
      TitleFont.Style = []
      Columns = <
        item
          Expanded = False
          FieldName = 'ParaName'
          Title.Caption = 'Para-Name'
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'HeristoNr'
          Visible = True
        end>
    end
    object grdParaDtl: TDBGrid
      AlignWithMargins = True
      Left = 3
      Top = 250
      Width = 939
      Height = 242
      Align = alBottom
      BorderStyle = bsNone
      DataSource = srcParaDtl
      Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgConfirmDelete, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
      TabOrder = 2
      TitleFont.Charset = DEFAULT_CHARSET
      TitleFont.Color = clWindowText
      TitleFont.Height = -11
      TitleFont.Name = 'Tahoma'
      TitleFont.Style = []
    end
  end
  object srcParaDtl: TDataSource
    Left = 352
    Top = 128
  end
end
