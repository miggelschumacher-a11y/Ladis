object GlimsImportForm: TGlimsImportForm
  Left = 0
  Top = 0
  Caption = 'Food-Lims-Importe'
  ClientHeight = 538
  ClientWidth = 763
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  OnClose = FormClose
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object JvPanel2: TJvPanel
    AlignWithMargins = True
    Left = 10
    Top = 0
    Width = 743
    Height = 538
    Margins.Left = 10
    Margins.Top = 0
    Margins.Right = 10
    Margins.Bottom = 0
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object JvPanel1: TJvPanel
      Left = 0
      Top = 0
      Width = 743
      Height = 33
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 0
      object Label1: TLabel
        Left = 0
        Top = 11
        Width = 10
        Height = 13
        Caption = 'PI'
      end
      object Label2: TLabel
        Left = 176
        Top = 8
        Width = 355
        Height = 19
        Caption = 'Probenbegleitschein muss gedruckt werden'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -16
        Font.Name = 'Tahoma'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object cmbPI: TJvComboBox
        Left = 15
        Top = 8
        Width = 145
        Height = 21
        Style = csDropDownList
        TabOrder = 0
        OnChange = cmbPIChange
      end
    end
    object JvPanel4: TJvPanel
      Left = 0
      Top = 33
      Width = 743
      Height = 505
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 1
      ExplicitHeight = 400
      object grdPruef: TJvDBUltimGrid
        Left = 0
        Top = 0
        Width = 743
        Height = 461
        Align = alClient
        DataSource = srcPruef
        PopupMenu = JvPopupMenu1
        TabOrder = 0
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -11
        TitleFont.Name = 'Tahoma'
        TitleFont.Style = []
        OnDrawColumnCell = grdPruefDrawColumnCell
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
          end
          item
            Expanded = False
            FieldName = 'AnalyseNr'
            Title.Caption = 'Analyse-Nr.'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'Bezeichnung'
            Title.Caption = 'Analysename'
            Width = 250
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'Ulfdnr'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'PA'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'KundeNr'
            Title.Caption = 'Kunde-Nr.'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'ID'
            Title.Caption = 'DB-ID'
            Visible = True
          end>
      end
      object JvDBNavigator1: TJvDBNavigator
        Left = 0
        Top = 461
        Width = 743
        Height = 25
        DataSource = srcPruef
        VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast]
        Align = alBottom
        Kind = dbnHorizontal
        TabOrder = 1
        ExplicitTop = 312
      end
      object JvStatusBar1: TJvStatusBar
        Left = 0
        Top = 486
        Width = 743
        Height = 19
        Panels = <>
        SimplePanel = True
        ExplicitTop = 485
      end
    end
  end
  object srcPruef: TJvDataSource
    OnDataSetScrolled = srcPruefDataSetScrolled
    Left = 304
    Top = 248
  end
  object JvTimer1: TJvTimer
    Enabled = False
    OnTimer = JvTimer1Timer
    Left = 520
    Top = 184
  end
  object BindScopeDB1: TBindScopeDB
    DataSource = srcPruef
    Left = 160
    Top = 104
  end
  object BindingsList1: TBindingsList
    Methods = <>
    OutputConverters = <>
    UseAppManager = True
    Left = 256
    Top = 112
    object cmbPI_Bind: TBindList
      Category = 'Listen'
      ControlComponent = cmbPI
      SourceComponent = BindScopeDB1
      FormatExpressions = <
        item
          ControlExpression = 'Text'
          SourceExpression = 'PI.Text'
        end>
      FormatControlExpressions = <>
      ClearControlExpressions = <>
      AutoFill = False
    end
  end
  object JvPopupMenu1: TJvPopupMenu
    ImageMargin.Left = 0
    ImageMargin.Top = 0
    ImageMargin.Right = 0
    ImageMargin.Bottom = 0
    ImageSize.Height = 0
    ImageSize.Width = 0
    Left = 176
    Top = 248
    object mnPIoeffnen: TMenuItem
      Caption = #214'ffne PI'
      OnClick = mnPIoeffnenClick
    end
    object mnKundeOeffnen: TMenuItem
      Caption = #214'ffne Kunde '
      OnClick = mnKundeOeffnenClick
    end
    object mnAnalyseoeffnen: TMenuItem
      Caption = #214'ffne Analyse '
      OnClick = mnAnalyseoeffnenClick
    end
  end
end
