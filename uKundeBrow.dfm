object KundenBrow: TKundenBrow
  Left = 0
  Top = 0
  Caption = 'Kunden'
  ClientHeight = 561
  ClientWidth = 538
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
  object Panel2: TPanel
    AlignWithMargins = True
    Left = 10
    Top = 0
    Width = 518
    Height = 551
    Margins.Left = 10
    Margins.Top = 0
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object Panel1: TPanel
      Left = 0
      Top = 0
      Width = 518
      Height = 39
      Margins.Left = 10
      Margins.Top = 0
      Margins.Right = 10
      Margins.Bottom = 10
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 0
      object Label1: TLabel
        Left = 88
        Top = 18
        Width = 35
        Height = 13
        Caption = 'Suchen'
      end
      object btnAuswaehlen: TButton
        Left = 0
        Top = 8
        Width = 75
        Height = 25
        Caption = 'Ausw'#228'hlen'
        TabOrder = 0
        OnClick = btnAuswaehlenClick
      end
      object edSuchKunde: TJvEdit
        Left = 127
        Top = 12
        Width = 121
        Height = 21
        EmptyValue = 'Firma'
        TabOrder = 1
        OnChange = edSuchKundeChange
      end
    end
    object grdKunde: TJvDBGrid
      Left = 0
      Top = 39
      Width = 518
      Height = 487
      Align = alClient
      DataSource = srcKunde
      Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgAlwaysShowSelection, dgConfirmDelete, dgCancelOnExit, dgMultiSelect, dgTitleClick, dgTitleHotTrack]
      TabOrder = 1
      TitleFont.Charset = DEFAULT_CHARSET
      TitleFont.Color = clWindowText
      TitleFont.Height = -11
      TitleFont.Name = 'Tahoma'
      TitleFont.Style = []
      OnDblClick = btnAuswaehlenClick
      ClearSelection = False
      MultiSelect = True
      SelectColumnsDialogStrings.Caption = 'Select columns'
      SelectColumnsDialogStrings.OK = '&OK'
      SelectColumnsDialogStrings.NoSelectionWarning = 'At least one column must be visible!'
      EditControls = <>
      RowsHeight = 17
      TitleRowHeight = 17
      Columns = <
        item
          Expanded = False
          FieldName = 'Nummer'
          Width = 74
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'Firma'
          Width = 400
          Visible = True
        end>
    end
    object JvDBNavigator1: TJvDBNavigator
      Left = 0
      Top = 526
      Width = 518
      Height = 25
      DataSource = srcKunde
      VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast, nbRefresh]
      Align = alBottom
      Kind = dbnHorizontal
      TabOrder = 2
    end
  end
  object srcKunde: TDataSource
    Left = 272
    Top = 184
  end
  object mtKundenMessageData: TJvMemoryData
    FieldDefs = <>
    Left = 184
    Top = 272
    object mtKundenMessageDataNummer: TIntegerField
      FieldName = 'Nummer'
    end
    object mtKundenMessageDataFirma: TStringField
      FieldName = 'Firma'
      Size = 40
    end
  end
end
