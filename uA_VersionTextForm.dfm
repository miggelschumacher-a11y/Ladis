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
    object pnSelect: TRelativePanel
      Left = 0
      Top = 506
      Width = 829
      Height = 35
      ControlCollection = <
        item
          Control = btnSelect
          AlignBottomWithPanel = False
          AlignHorizontalCenterWithPanel = True
          AlignLeftWithPanel = False
          AlignRightWithPanel = False
          AlignTopWithPanel = True
          AlignVerticalCenterWithPanel = False
        end>
      Align = alBottom
      BevelOuter = bvNone
      TabOrder = 0
      ExplicitTop = 505
      DesignSize = (
        829
        35)
      object btnSelect: TJvBitBtn
        AlignWithMargins = True
        Left = 326
        Top = 3
        Width = 176
        Height = 25
        Anchors = []
        Kind = bkOK
        NumGlyphs = 2
        TabOrder = 0
        OnClick = btnSelectClick
      end
    end
    object JvPanel7: TJvPanel
      Left = 0
      Top = 0
      Width = 829
      Height = 506
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 1
      ExplicitTop = 30
      ExplicitWidth = 321
      ExplicitHeight = 451
      object JvDBNavigator1: TJvDBNavigator
        Left = 0
        Top = 481
        Width = 829
        Height = 25
        DataSource = srcA_VersionText
        VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast, nbInsert, nbDelete, nbPost, nbCancel]
        Align = alBottom
        TabOrder = 0
      end
      object JvPanel2: TJvPanel
        Left = 0
        Top = 0
        Width = 321
        Height = 481
        Margins.Left = 10
        Margins.Top = 0
        Margins.Right = 10
        Margins.Bottom = 10
        Align = alLeft
        BevelOuter = bvNone
        TabOrder = 1
        ExplicitHeight = 506
        object grdA_VersionText: TJvDBGrid
          Left = 0
          Top = 30
          Width = 321
          Height = 451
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
            end
            item
              Expanded = False
              FieldName = 'AngelegtVon '
              ReadOnly = True
              Title.Caption = 'Angelegt von '
              Width = 100
              Visible = True
            end
            item
              Expanded = False
              FieldName = 'AngelegtAm'
              ReadOnly = True
              Title.Caption = 'Angelegt am'
              Width = 110
              Visible = True
            end>
        end
        object JvPanel6: TJvPanel
          Left = 0
          Top = 0
          Width = 321
          Height = 30
          Align = alTop
          BevelOuter = bvNone
          TabOrder = 1
          object Label1: TLabel
            Left = 16
            Top = 8
            Width = 77
            Height = 15
            Caption = 'Such Nummer'
          end
          object edNummer: TJvEdit
            Left = 100
            Top = 5
            Width = 69
            Height = 23
            MaxLength = 5
            TabOrder = 0
            Text = ''
            OnChange = edNummerChange
            NumbersOnly = True
          end
        end
      end
      object JvPanel3: TJvPanel
        AlignWithMargins = True
        Left = 324
        Top = 0
        Width = 505
        Height = 481
        Margins.Top = 0
        Margins.Right = 0
        Margins.Bottom = 0
        Align = alClient
        BevelOuter = bvNone
        TabOrder = 2
        ExplicitLeft = 3
        ExplicitWidth = 826
        ExplicitHeight = 506
        object JvPanel4: TJvPanel
          AlignWithMargins = True
          Left = 3
          Top = 0
          Width = 502
          Height = 257
          Margins.Top = 0
          Margins.Right = 0
          Margins.Bottom = 0
          Align = alTop
          BevelOuter = bvNone
          TabOrder = 0
          ExplicitWidth = 823
          object Label3: TLabel
            Left = 0
            Top = 0
            Width = 502
            Height = 30
            Align = alTop
            Alignment = taCenter
            Caption = 'Deutsch'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -16
            Font.Name = 'Segoe UI'
            Font.Style = []
            ParentFont = False
            ExplicitWidth = 510
          end
          object DBMemo1: TDBMemo
            Left = 0
            Top = 30
            Width = 502
            Height = 227
            Align = alClient
            BevelInner = bvNone
            BorderStyle = bsNone
            DataField = 'InhaltDE'
            DataSource = srcA_VersionText
            TabOrder = 0
            ExplicitWidth = 823
          end
        end
        object JvPanel5: TJvPanel
          AlignWithMargins = True
          Left = 3
          Top = 260
          Width = 502
          Height = 221
          Margins.Top = 0
          Margins.Right = 0
          Margins.Bottom = 0
          Align = alClient
          BevelOuter = bvNone
          TabOrder = 1
          ExplicitWidth = 823
          ExplicitHeight = 246
          object Label2: TLabel
            Left = 0
            Top = 0
            Width = 502
            Height = 30
            Align = alTop
            Alignment = taCenter
            Caption = 'Englisch'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -16
            Font.Name = 'Segoe UI'
            Font.Style = []
            ParentFont = False
            ExplicitWidth = 510
          end
          object DBMemo2: TDBMemo
            Left = 0
            Top = 30
            Width = 502
            Height = 191
            Align = alClient
            BevelInner = bvNone
            BorderStyle = bsNone
            DataField = 'InhaltEN'
            DataSource = srcA_VersionText
            TabOrder = 0
            ExplicitWidth = 823
            ExplicitHeight = 216
          end
        end
        object JvxSplitter1: TJvxSplitter
          Left = 0
          Top = 257
          Width = 505
          Height = 3
          ControlFirst = JvPanel4
          ControlSecond = JvPanel5
          Align = alTop
          ExplicitWidth = 826
        end
      end
    end
  end
  object srcA_VersionText: TJvDataSource
    OnDataSetScrolled = srcA_VersionTextDataSetScrolled
    Left = 442
    Top = 368
  end
end
