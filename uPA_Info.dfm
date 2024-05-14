object PA_InfoForm: TPA_InfoForm
  Left = 0
  Top = 0
  Caption = 'PA-Info'
  ClientHeight = 518
  ClientWidth = 1100
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  OnClose = FormClose
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object JvPanel1: TJvPanel
    AlignWithMargins = True
    Left = 10
    Top = 0
    Width = 1080
    Height = 508
    Margins.Left = 10
    Margins.Top = 0
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object pnTop: TJvPanel
      AlignWithMargins = True
      Left = 0
      Top = 33
      Width = 1080
      Height = 475
      Margins.Left = 0
      Margins.Top = 0
      Margins.Right = 0
      Margins.Bottom = 0
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 0
      object JvPanel2: TJvPanel
        AlignWithMargins = True
        Left = 0
        Top = 0
        Width = 1080
        Height = 475
        Margins.Left = 0
        Margins.Top = 0
        Margins.Right = 0
        Margins.Bottom = 0
        Align = alClient
        BevelOuter = bvNone
        TabOrder = 0
        object pnPA: TJvPanel
          AlignWithMargins = True
          Left = 0
          Top = 0
          Width = 185
          Height = 475
          Margins.Left = 0
          Margins.Top = 0
          Margins.Right = 0
          Margins.Bottom = 0
          Align = alLeft
          BevelOuter = bvNone
          TabOrder = 0
          ExplicitHeight = 456
          object grdPA: TJvDBUltimGrid
            AlignWithMargins = True
            Left = 0
            Top = 0
            Width = 182
            Height = 456
            Margins.Left = 0
            Margins.Top = 0
            Margins.Bottom = 0
            Align = alClient
            BorderStyle = bsNone
            DataSource = srcPA
            TabOrder = 0
            TitleFont.Charset = DEFAULT_CHARSET
            TitleFont.Color = clWindowText
            TitleFont.Height = -11
            TitleFont.Name = 'Tahoma'
            TitleFont.Style = []
            OnDrawColumnCell = grdPADrawColumnCell
            BevelInner = bvNone
            SelectColumnsDialogStrings.Caption = 'Select columns'
            SelectColumnsDialogStrings.OK = '&OK'
            SelectColumnsDialogStrings.NoSelectionWarning = 'At least one column must be visible!'
            EditControls = <>
            RowsHeight = 17
            TitleRowHeight = 17
            OnCheckIfBooleanField = grdPACheckIfBooleanField
            Columns = <
              item
                Expanded = False
                FieldName = 'PA'
                PopupMenu = PopupMenu3
                ReadOnly = True
                Visible = True
              end
              item
                Expanded = False
                FieldName = 'Exists'
                PopupMenu = PopupMenu3
                ReadOnly = True
                Width = 36
                Visible = True
              end
              item
                Expanded = False
                FieldName = 'select'
                PopupMenu = PopupMenu3
                Visible = True
              end>
          end
          object JvStatusBar4: TJvStatusBar
            Left = 0
            Top = 456
            Width = 185
            Height = 19
            Panels = <>
            SimplePanel = True
            ExplicitTop = 437
          end
        end
        object pnPI: TJvPanel
          AlignWithMargins = True
          Left = 185
          Top = 0
          Width = 143
          Height = 475
          Margins.Left = 0
          Margins.Top = 0
          Margins.Right = 0
          Margins.Bottom = 0
          Align = alClient
          BevelOuter = bvNone
          TabOrder = 1
          ExplicitHeight = 456
          object grdPI: TJvDBUltimGrid
            Left = 0
            Top = 0
            Width = 143
            Height = 456
            Align = alClient
            BorderStyle = bsNone
            DataSource = srcPI
            Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgConfirmDelete, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
            PopupMenu = PopupMenu2
            TabOrder = 0
            TitleFont.Charset = DEFAULT_CHARSET
            TitleFont.Color = clWindowText
            TitleFont.Height = -11
            TitleFont.Name = 'Tahoma'
            TitleFont.Style = []
            BevelInner = bvNone
            SelectColumnsDialogStrings.Caption = 'Select columns'
            SelectColumnsDialogStrings.OK = '&OK'
            SelectColumnsDialogStrings.NoSelectionWarning = 'At least one column must be visible!'
            EditControls = <>
            RowsHeight = 17
            TitleRowHeight = 17
            Columns = <
              item
                Expanded = False
                FieldName = 'PI'
                Visible = True
              end>
          end
          object JvStatusBar2: TJvStatusBar
            Left = 0
            Top = 456
            Width = 143
            Height = 19
            Panels = <>
            SimplePanel = True
            ExplicitTop = 437
          end
        end
        object pnProbe: TJvPanel
          AlignWithMargins = True
          Left = 328
          Top = 0
          Width = 752
          Height = 475
          Margins.Left = 0
          Margins.Top = 0
          Margins.Right = 0
          Margins.Bottom = 0
          Align = alRight
          BevelOuter = bvNone
          Padding.Left = 3
          TabOrder = 2
          ExplicitHeight = 456
          object JvStatusBar3: TJvStatusBar
            Left = 3
            Top = 456
            Width = 749
            Height = 19
            Panels = <>
            SimplePanel = True
            ExplicitTop = 437
          end
          object grdAnalyse: TJvDBUltimGrid
            Left = 3
            Top = 0
            Width = 749
            Height = 456
            Hint = 'Doppelklick '#246'ffnet Analyse'
            Align = alClient
            BorderStyle = bsNone
            DataSource = srcProbenAnalyse
            Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgConfirmDelete, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
            ParentShowHint = False
            PopupMenu = PopupMenu1
            ShowHint = True
            TabOrder = 1
            TitleFont.Charset = DEFAULT_CHARSET
            TitleFont.Color = clWindowText
            TitleFont.Height = -11
            TitleFont.Name = 'Tahoma'
            TitleFont.Style = []
            OnDblClick = mnShowProbeClick
            BevelInner = bvNone
            SelectColumnsDialogStrings.Caption = 'Select columns'
            SelectColumnsDialogStrings.OK = '&OK'
            SelectColumnsDialogStrings.NoSelectionWarning = 'At least one column must be visible!'
            EditControls = <>
            RowsHeight = 17
            TitleRowHeight = 17
            Columns = <
              item
                Expanded = False
                FieldName = 'AnalyseNr'
                Visible = True
              end
              item
                Expanded = False
                FieldName = 'AnalyseName'
                Width = 236
                Visible = True
              end
              item
                Expanded = False
                FieldName = 'Ulfd'
                Visible = True
              end
              item
                Expanded = False
                FieldName = 'PB'
                Visible = True
              end>
          end
        end
      end
    end
    object pnMitte: TJvPanel
      AlignWithMargins = True
      Left = 0
      Top = 0
      Width = 1080
      Height = 33
      Margins.Left = 0
      Margins.Top = 0
      Margins.Right = 0
      Margins.Bottom = 0
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 1
      object Label1: TLabel
        Left = 0
        Top = 12
        Width = 48
        Height = 13
        Caption = 'PA-Status'
      end
      object Label2: TLabel
        Left = 219
        Top = 12
        Width = 32
        Height = 13
        Caption = 'Von-PI'
      end
      object Label3: TLabel
        Left = 385
        Top = 12
        Width = 27
        Height = 13
        Caption = 'Bis-PI'
      end
      object cmbExist: TJvComboBox
        Left = 54
        Top = 6
        Width = 92
        Height = 21
        TabOrder = 0
        Text = 'Alle'
        OnChange = cmbExistChange
        Items.Strings = (
          'Alle'
          'Existiert'
          'Existiert nicht')
        ItemIndex = 0
      end
      object edVonPI: TJvEdit
        Left = 256
        Top = 6
        Width = 121
        Height = 21
        MaxLength = 10
        TabOrder = 1
        NumbersOnly = True
      end
      object edBisPI: TJvEdit
        Left = 417
        Top = 6
        Width = 121
        Height = 21
        MaxLength = 10
        TabOrder = 2
        NumbersOnly = True
      end
      object btnStart: TButton
        Left = 544
        Top = 3
        Width = 121
        Height = 25
        Caption = 'Hole Daten aus Ladis'
        TabOrder = 3
        OnClick = btnStartClick
      end
    end
  end
  object srcProbenAnalyse: TJvDataSource
    Left = 344
    Top = 136
  end
  object srcPA: TJvDataSource
    OnRecordChanged = srcPARecordChanged
    Left = 272
    Top = 136
  end
  object srcPI: TJvDataSource
    OnDataSetScrolled = srcPIDataSetScrolled
    Left = 272
    Top = 208
  end
  object PopupMenu1: TPopupMenu
    Left = 544
    Top = 152
    object mnShowProbe: TMenuItem
      Caption = #214'ffne Probenanalyse'
      OnClick = mnShowProbeClick
    end
  end
  object PopupMenu2: TPopupMenu
    Left = 216
    Top = 176
    object OeffnePI: TMenuItem
      Caption = #214'ffne PI'
      OnClick = OeffnePIClick
    end
  end
  object PopupMenu3: TPopupMenu
    Left = 64
    Top = 184
    object Alleauswhlen1: TMenuItem
      Caption = 'Alle ausw'#228'hlen'
      OnClick = Alleauswhlen1Click
    end
    object Allenichtauswhlen1: TMenuItem
      Caption = 'Alle nicht ausw'#228'hlen'
      OnClick = Allenichtauswhlen1Click
    end
    object N1: TMenuItem
      Caption = '-'
    end
    object mnPAkopieren: TMenuItem
      Caption = 'PA kopieren'
      OnClick = mnPAkopierenClick
    end
    object PAprfen1: TMenuItem
      Caption = 'Diesen PA pr'#252'fen'
      OnClick = PAprfen1Click
    end
    object AlleselektiertenPAprfen1: TMenuItem
      Caption = 'Alle selektierten PA pr'#252'fen'
      OnClick = AlleselektiertenPAprfen1Click
    end
  end
end
