object UniLabAuftragF: TUniLabAuftragF
  Left = 0
  Top = 0
  Caption = 'UniLab-Auftrag'
  ClientHeight = 374
  ClientWidth = 984
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  OnClose = FormClose
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object Panel1: TPanel
    AlignWithMargins = True
    Left = 10
    Top = 10
    Width = 964
    Height = 354
    Margins.Left = 10
    Margins.Top = 10
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object Panel2: TPanel
      Left = 0
      Top = 67
      Width = 964
      Height = 287
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 0
      object grdDetail: TDBGrid
        Left = 0
        Top = 0
        Width = 964
        Height = 287
        Align = alClient
        DataSource = srcDetail
        Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgAlwaysShowSelection, dgConfirmDelete, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
        TabOrder = 0
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -11
        TitleFont.Name = 'Tahoma'
        TitleFont.Style = []
      end
    end
    object Panel3: TPanel
      Left = 0
      Top = 0
      Width = 964
      Height = 67
      Align = alTop
      BevelOuter = bvNone
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clBlack
      Font.Height = -16
      Font.Name = 'Tahoma'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 1
      object Label1: TLabel
        Left = 416
        Top = 22
        Width = 49
        Height = 19
        Caption = 'DB-ID'
      end
      object Label2: TLabel
        Left = 0
        Top = 1
        Width = 115
        Height = 19
        Caption = 'Importiert am'
      end
      object Label3: TLabel
        Left = 0
        Top = 22
        Width = 123
        Height = 19
        Caption = 'Artikelnummer'
      end
      object Label4: TLabel
        Left = 0
        Top = 43
        Width = 109
        Height = 19
        Caption = 'Beschreibung'
      end
      object DBText1: TDBText
        Left = 472
        Top = 22
        Width = 71
        Height = 19
        AutoSize = True
        DataField = 'ID'
        DataSource = srcMaster
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clBlue
        Font.Height = -16
        Font.Name = 'Tahoma'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object DBText4: TDBText
        Left = 136
        Top = 43
        Width = 71
        Height = 19
        AutoSize = True
        DataField = 'ArtikelBez'
        DataSource = srcMaster
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clBlue
        Font.Height = -16
        Font.Name = 'Tahoma'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object DBText2: TDBText
        Left = 136
        Top = 1
        Width = 71
        Height = 19
        AutoSize = True
        DataField = 'EingangAm'
        DataSource = srcMaster
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clBlue
        Font.Height = -16
        Font.Name = 'Tahoma'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object DBText3: TDBText
        Left = 136
        Top = 22
        Width = 71
        Height = 19
        AutoSize = True
        DataField = 'Artikelnummer'
        DataSource = srcMaster
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clBlue
        Font.Height = -16
        Font.Name = 'Tahoma'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object DBText5: TDBText
        Left = 472
        Top = 1
        Width = 71
        Height = 19
        AutoSize = True
        DataField = 'LadisPI'
        DataSource = srcMaster
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clBlue
        Font.Height = -16
        Font.Name = 'Tahoma'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object Label6: TLabel
        Left = 416
        Top = 1
        Width = 18
        Height = 19
        Caption = 'PI'
      end
    end
  end
  object srcMaster: TDataSource
    Left = 296
    Top = 152
  end
  object srcDetail: TDataSource
    Left = 376
    Top = 152
  end
end
