object DoppelteForm: TDoppelteForm
  Left = 0
  Top = 0
  Caption = 'Doppelte'
  ClientHeight = 661
  ClientWidth = 971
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
  object pnMain: TJvPanel
    AlignWithMargins = True
    Left = 10
    Top = 0
    Width = 951
    Height = 661
    Margins.Left = 10
    Margins.Top = 0
    Margins.Right = 10
    Margins.Bottom = 0
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object pnProbe: TJvPanel
      Left = 0
      Top = 0
      Width = 361
      Height = 603
      Margins.Left = 10
      Margins.Top = 0
      Margins.Right = 10
      Margins.Bottom = 10
      Align = alLeft
      BevelOuter = bvNone
      TabOrder = 0
      object pnProbeAll: TJvPanel
        AlignWithMargins = True
        Left = 0
        Top = 0
        Width = 359
        Height = 603
        Margins.Left = 0
        Margins.Top = 0
        Margins.Right = 2
        Margins.Bottom = 0
        Align = alClient
        BevelOuter = bvNone
        TabOrder = 0
        object Label1: TLabel
          AlignWithMargins = True
          Left = 3
          Top = 3
          Width = 353
          Height = 15
          Align = alTop
          Alignment = taCenter
          Caption = 'ProbenType'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          ExplicitWidth = 66
        end
        object grdProbe: TJvDBUltimGrid
          Left = 0
          Top = 54
          Width = 359
          Height = 524
          Align = alClient
          DataSource = srcProbe
          Options = [dgEditing, dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
          TabOrder = 0
          TitleFont.Charset = DEFAULT_CHARSET
          TitleFont.Color = clWindowText
          TitleFont.Height = -12
          TitleFont.Name = 'Segoe UI'
          TitleFont.Style = []
          OnDrawColumnCell = grdProbeDrawColumnCell
          OnDblClick = grdPruefDblClick
          SelectColumnsDialogStrings.Caption = 'Select columns'
          SelectColumnsDialogStrings.OK = '&OK'
          SelectColumnsDialogStrings.NoSelectionWarning = 'At least one column must be visible!'
          CanDelete = False
          EditControls = <>
          RowsHeight = 19
          TitleRowHeight = 19
          OnCheckIfBooleanField = grdProbeCheckIfBooleanField
          Columns = <
            item
              Expanded = False
              FieldName = 'Select'
              Visible = True
            end
            item
              Expanded = False
              FieldName = 'RecNo'
              ReadOnly = True
              Visible = True
            end
            item
              Expanded = False
              FieldName = 'PI'
              ReadOnly = True
              Visible = True
            end
            item
              Expanded = False
              FieldName = 'Datei'
              ReadOnly = True
              Title.Caption = 'Dateiname'
              Width = 100
              Visible = True
            end>
        end
        object JvDBNavigator1: TJvDBNavigator
          Left = 0
          Top = 578
          Width = 359
          Height = 25
          DataSource = srcProbe
          VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast]
          Align = alBottom
          TabOrder = 1
        end
        object pnProbeTop: TJvPanel
          AlignWithMargins = True
          Left = 2
          Top = 21
          Width = 357
          Height = 33
          Margins.Left = 2
          Margins.Top = 0
          Margins.Right = 0
          Margins.Bottom = 0
          Align = alTop
          BevelOuter = bvNone
          TabOrder = 2
          object Label4: TLabel
            Left = 0
            Top = 8
            Width = 51
            Height = 15
            Caption = 'PI suchen'
          end
          object edProbePI: TJvEdit
            Left = 57
            Top = 4
            Width = 80
            Height = 23
            MaxLength = 10
            TabOrder = 0
            Text = ''
            OnChange = edProbePIChange
            NumbersOnly = True
          end
        end
      end
    end
    object RelativePanel1: TRelativePanel
      Left = 0
      Top = 603
      Width = 951
      Height = 58
      ControlCollection = <
        item
          Control = Button1
          AlignBottomWithPanel = False
          AlignHorizontalCenterWithPanel = True
          AlignLeftWithPanel = False
          AlignRightWithPanel = False
          AlignTopWithPanel = False
          AlignVerticalCenterWithPanel = False
        end
        item
          Control = JvStatusBar1
          AlignBottomWithPanel = True
          AlignHorizontalCenterWithPanel = False
          AlignLeftWithPanel = False
          AlignRightWithPanel = False
          AlignTopWithPanel = False
          AlignVerticalCenterWithPanel = False
        end>
      Align = alBottom
      BevelOuter = bvNone
      TabOrder = 1
      DesignSize = (
        951
        58)
      object Button1: TButton
        Left = 375
        Top = 7
        Width = 201
        Height = 25
        Anchors = []
        Caption = 'L'#246'sche Auswahl und reorganisiere'
        TabOrder = 0
        OnClick = Button1Click
      end
      object JvStatusBar1: TJvStatusBar
        Left = 3
        Top = 39
        Width = 817
        Height = 19
        Anchors = []
        Panels = <
          item
            Width = 200
          end
          item
            Width = 200
          end>
      end
    end
    object pnPruef: TJvPanel
      Left = 361
      Top = 0
      Width = 590
      Height = 603
      Margins.Left = 10
      Margins.Top = 0
      Margins.Right = 10
      Margins.Bottom = 10
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 2
      object Label2: TLabel
        AlignWithMargins = True
        Left = 3
        Top = 3
        Width = 584
        Height = 15
        Align = alTop
        Alignment = taCenter
        Caption = 'PruefType'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
        ExplicitWidth = 57
      end
      object grdPruef: TJvDBUltimGrid
        Left = 0
        Top = 54
        Width = 590
        Height = 524
        Align = alClient
        DataSource = srcPruef
        Options = [dgEditing, dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
        TabOrder = 0
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -12
        TitleFont.Name = 'Segoe UI'
        TitleFont.Style = []
        OnDrawColumnCell = grdProbeDrawColumnCell
        OnDblClick = grdPruefDblClick
        SelectColumnsDialogStrings.Caption = 'Select columns'
        SelectColumnsDialogStrings.OK = '&OK'
        SelectColumnsDialogStrings.NoSelectionWarning = 'At least one column must be visible!'
        CanDelete = False
        EditControls = <>
        RowsHeight = 19
        TitleRowHeight = 19
        OnCheckIfBooleanField = grdProbeCheckIfBooleanField
        Columns = <
          item
            Expanded = False
            FieldName = 'Select'
            Width = 38
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'RecNo'
            ReadOnly = True
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'PI'
            ReadOnly = True
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'Ulfd'
            ReadOnly = True
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'PB_Nr'
            ReadOnly = True
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'PaNr'
            ReadOnly = True
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'Dateiname'
            ReadOnly = True
            Width = 120
            Visible = True
          end>
      end
      object JvDBNavigator3: TJvDBNavigator
        Left = 0
        Top = 578
        Width = 590
        Height = 25
        DataSource = srcPruef
        VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast]
        Align = alBottom
        TabOrder = 1
      end
      object pnPruefTop: TJvPanel
        AlignWithMargins = True
        Left = 2
        Top = 21
        Width = 588
        Height = 33
        Margins.Left = 2
        Margins.Top = 0
        Margins.Right = 0
        Margins.Bottom = 0
        Align = alTop
        BevelOuter = bvNone
        TabOrder = 2
        object Label3: TLabel
          Left = 0
          Top = 8
          Width = 51
          Height = 15
          Caption = 'PI suchen'
        end
        object edPruefPI: TJvEdit
          Left = 57
          Top = 4
          Width = 80
          Height = 23
          MaxLength = 10
          TabOrder = 0
          Text = ''
          OnChange = edPruefPIChange
          NumbersOnly = True
        end
      end
    end
  end
  object srcPruef: TJvDataSource
    OnDataSetScrolled = srcPruefDataSetScrolled
    Left = 218
    Top = 328
  end
  object srcProbe: TJvDataSource
    OnDataSetScrolled = srcProbeDataSetScrolled
    Left = 138
    Top = 328
  end
end
