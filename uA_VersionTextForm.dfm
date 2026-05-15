object A_VersionTextForm: TA_VersionTextForm
  Left = 0
  Top = 0
  Caption = 'A-Version-Texte'
  ClientHeight = 561
  ClientWidth = 849
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnClose = FormClose
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnShow = FormShow
  TextHeight = 15
  object JvPanel1: TJvPanel
    AlignWithMargins = True
    Left = 10
    Top = 10
    Width = 829
    Height = 541
    Margins.Left = 10
    Margins.Top = 10
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    ExplicitLeft = 336
    ExplicitTop = 232
    ExplicitWidth = 185
    ExplicitHeight = 41
    object JvDBNavigator1: TJvDBNavigator
      Left = 0
      Top = 516
      Width = 829
      Height = 25
      DataSource = srcA_VersionText
      VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast, nbInsert, nbDelete, nbEdit]
      Align = alBottom
      TabOrder = 0
      ExplicitTop = 521
    end
    object JvPanel2: TJvPanel
      Left = 0
      Top = 0
      Width = 83
      Height = 516
      Margins.Left = 10
      Margins.Top = 0
      Margins.Right = 10
      Margins.Bottom = 10
      Align = alLeft
      BevelOuter = bvNone
      TabOrder = 1
      object Label1: TLabel
        Left = 0
        Top = 0
        Width = 83
        Height = 21
        Align = alTop
        Alignment = taCenter
        Caption = 'Nummer'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -16
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
        ExplicitWidth = 63
      end
      object grdA_VersionText: TJvDBGrid
        Left = 0
        Top = 21
        Width = 83
        Height = 495
        Align = alClient
        BorderStyle = bsNone
        DataSource = srcA_VersionText
        Options = [dgEditing, dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgAlwaysShowSelection, dgConfirmDelete, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
        TabOrder = 0
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -12
        TitleFont.Name = 'Segoe UI'
        TitleFont.Style = []
        BevelInner = bvNone
        SelectColumnsDialogStrings.Caption = 'Select columns'
        SelectColumnsDialogStrings.OK = '&OK'
        SelectColumnsDialogStrings.NoSelectionWarning = 'At least one column must be visible!'
        CanDelete = False
        EditControls = <>
        RowsHeight = 19
        TitleRowHeight = 19
        BooleanEditor = False
        Columns = <
          item
            Expanded = False
            FieldName = 'Nummer'
            Visible = True
          end>
      end
    end
    object JvPanel3: TJvPanel
      AlignWithMargins = True
      Left = 86
      Top = 0
      Width = 743
      Height = 516
      Margins.Top = 0
      Margins.Right = 0
      Margins.Bottom = 0
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 2
      ExplicitLeft = 256
      ExplicitTop = 216
      ExplicitWidth = 185
      ExplicitHeight = 41
      object JvPanel4: TJvPanel
        AlignWithMargins = True
        Left = 3
        Top = 0
        Width = 740
        Height = 257
        Margins.Top = 0
        Margins.Right = 0
        Margins.Bottom = 0
        Align = alTop
        BevelOuter = bvNone
        TabOrder = 0
        ExplicitWidth = 723
        object Label3: TLabel
          Left = 0
          Top = 0
          Width = 740
          Height = 21
          Align = alTop
          Alignment = taCenter
          Caption = 'Deutsch'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -16
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          ExplicitWidth = 56
        end
        object DBMemo1: TDBMemo
          Left = 0
          Top = 21
          Width = 740
          Height = 236
          Align = alClient
          BevelInner = bvNone
          BorderStyle = bsNone
          DataField = 'InhaltDE'
          DataSource = srcA_VersionText
          TabOrder = 0
          ExplicitWidth = 682
          ExplicitHeight = 297
        end
      end
      object JvPanel5: TJvPanel
        AlignWithMargins = True
        Left = 3
        Top = 260
        Width = 740
        Height = 256
        Margins.Top = 0
        Margins.Right = 0
        Margins.Bottom = 0
        Align = alClient
        BevelOuter = bvNone
        TabOrder = 1
        ExplicitTop = 0
        ExplicitWidth = 318
        ExplicitHeight = 584
        object Label2: TLabel
          Left = 0
          Top = 0
          Width = 740
          Height = 21
          Align = alTop
          Alignment = taCenter
          Caption = 'Englisch'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -16
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          ExplicitWidth = 57
        end
        object DBMemo2: TDBMemo
          Left = 0
          Top = 21
          Width = 740
          Height = 235
          Align = alClient
          BevelInner = bvNone
          BorderStyle = bsNone
          DataField = 'InhaltEN'
          DataSource = srcA_VersionText
          TabOrder = 0
          ExplicitWidth = 682
          ExplicitHeight = 270
        end
      end
      object JvxSplitter1: TJvxSplitter
        Left = 0
        Top = 257
        Width = 743
        Height = 3
        ControlFirst = JvPanel4
        ControlSecond = JvPanel5
        Align = alTop
        ExplicitLeft = 10
        ExplicitTop = 327
        ExplicitWidth = 726
      end
    end
  end
  object srcA_VersionText: TJvDataSource
    Left = 442
    Top = 368
  end
end
