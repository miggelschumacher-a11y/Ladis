object PruefBrow: TPruefBrow
  Left = 0
  Top = 0
  Caption = 'PruefBrow'
  ClientHeight = 675
  ClientWidth = 1140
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
  object JvPanel1: TJvPanel
    AlignWithMargins = True
    Left = 10
    Top = 0
    Width = 1120
    Height = 665
    Margins.Left = 10
    Margins.Top = 0
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    ExplicitWidth = 1026
    object JvPanel2: TJvPanel
      Left = 0
      Top = 0
      Width = 1120
      Height = 121
      Margins.Left = 10
      Margins.Top = 0
      Margins.Right = 10
      Margins.Bottom = 10
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 0
      ExplicitWidth = 1026
      object Label8: TLabel
        Left = 175
        Top = 98
        Width = 18
        Height = 13
        Caption = 'Von'
      end
      object Label9: TLabel
        Left = 320
        Top = 98
        Width = 13
        Height = 13
        Caption = 'Bis'
      end
      object btnLoad: TButton
        Left = 18
        Top = 88
        Width = 145
        Height = 25
        Caption = 'Daten laden'
        TabOrder = 0
        OnClick = btnLoadClick
      end
      object grpFilter: TJvGroupBox
        Left = 0
        Top = 5
        Width = 1089
        Height = 81
        Caption = 'Filter'
        TabOrder = 1
        Checkable = True
        PropagateEnable = True
        OnCheckBoxClick = grpFilterCheckBoxClick
        object cmbAnalyseName: TJvComboBox
          Left = 491
          Top = 43
          Width = 145
          Height = 21
          Style = csDropDownList
          Sorted = True
          TabOrder = 5
          OnChange = cmbPIChange
        end
        object cmbAnalyseNr: TJvComboBox
          Left = 491
          Top = 18
          Width = 145
          Height = 21
          Style = csDropDownList
          Sorted = True
          TabOrder = 4
          OnChange = cmbPIChange
        end
        object cmbKundeName: TJvComboBox
          Left = 715
          Top = 43
          Width = 145
          Height = 21
          Style = csDropDownList
          Sorted = True
          TabOrder = 7
          OnChange = cmbPIChange
        end
        object cmbKundeNr: TJvComboBox
          Left = 715
          Top = 18
          Width = 145
          Height = 21
          Style = csDropDownList
          Sorted = True
          TabOrder = 6
          OnChange = cmbPIChange
        end
        object cmbPaNr: TJvComboBox
          Left = 263
          Top = 18
          Width = 145
          Height = 21
          Style = csDropDownList
          Sorted = True
          TabOrder = 2
          OnChange = cmbPIChange
        end
        object cmbPB: TJvComboBox
          Left = 54
          Top = 43
          Width = 145
          Height = 21
          Style = csDropDownList
          Sorted = True
          TabOrder = 1
          OnChange = cmbPIChange
        end
        object cmbPbDatum: TJvComboBox
          Left = 263
          Top = 43
          Width = 145
          Height = 21
          Style = csDropDownList
          Sorted = True
          TabOrder = 3
          OnChange = cmbPIChange
        end
        object cmbPI: TJvComboBox
          Left = 54
          Top = 18
          Width = 145
          Height = 21
          Style = csDropDownList
          Sorted = True
          TabOrder = 0
          OnChange = cmbPIChange
          Items.Strings = (
            '')
        end
        object Button1: TButton
          Left = 6
          Top = 17
          Width = 47
          Height = 23
          Caption = 'PI'
          TabOrder = 9
          OnClick = Button1Click
        end
        object Button2: TButton
          Left = 6
          Top = 42
          Width = 47
          Height = 23
          Caption = 'PB'
          TabOrder = 10
          OnClick = Button2Click
        end
        object cmbStatus: TJvComboBox
          Left = 925
          Top = 18
          Width = 145
          Height = 21
          Style = csDropDownList
          TabOrder = 11
          OnChange = cmbPIChange
        end
        object Button3: TButton
          Left = 204
          Top = 17
          Width = 58
          Height = 23
          Caption = 'Pa-Nr'
          TabOrder = 12
          OnClick = Button3Click
        end
        object Button4: TButton
          Left = 204
          Top = 42
          Width = 58
          Height = 23
          Caption = 'PB-Datum'
          TabOrder = 13
          OnClick = Button4Click
        end
        object Button5: TButton
          Left = 411
          Top = 17
          Width = 79
          Height = 23
          Caption = 'Analyse-Nr.'
          TabOrder = 14
          OnClick = Button5Click
        end
        object Button6: TButton
          Left = 411
          Top = 42
          Width = 79
          Height = 23
          Caption = 'Analyse-Name'
          TabOrder = 15
          OnClick = Button6Click
        end
        object Button7: TButton
          Left = 639
          Top = 17
          Width = 75
          Height = 23
          Caption = 'Kunde-Nr.'
          TabOrder = 16
          OnClick = Button7Click
        end
        object Button8: TButton
          Left = 639
          Top = 42
          Width = 75
          Height = 23
          Caption = 'Kunde-Name'
          TabOrder = 17
          OnClick = Button8Click
        end
        object Button9: TButton
          Left = 864
          Top = 17
          Width = 60
          Height = 23
          Caption = 'Status'
          TabOrder = 18
          OnClick = Button9Click
        end
        object cmbAuswahl: TJvComboBox
          Left = 925
          Top = 43
          Width = 145
          Height = 21
          Style = csDropDownList
          TabOrder = 19
          OnChange = cmbPIChange
          Items.Strings = (
            'Alle'
            'Ausgew'#228'hlte'
            'Nicht  ausgew'#228'hlte')
        end
        object Button10: TButton
          Left = 864
          Top = 42
          Width = 60
          Height = 23
          Caption = 'Ausw'#228'hlen'
          TabOrder = 20
          OnClick = Button10Click
        end
      end
      object cmbVonDatum: TJvDateTimePicker
        Left = 199
        Top = 92
        Width = 113
        Height = 21
        Date = 44657.353979108800000000
        Time = 44657.353979108800000000
        TabOrder = 2
        OnExit = cmbBisDatumExit
        DropDownDate = 44657.000000000000000000
      end
      object cmbBisDatum: TJvDateTimePicker
        Left = 338
        Top = 92
        Width = 113
        Height = 21
        Date = 44657.353992858800000000
        Time = 44657.353992858800000000
        TabOrder = 3
        OnExit = cmbBisDatumExit
        DropDownDate = 44657.000000000000000000
      end
      object chbNurLaufende: TJvCheckBox
        Left = 457
        Top = 96
        Width = 86
        Height = 17
        Caption = 'Nur Laufende'
        Checked = True
        State = cbChecked
        TabOrder = 4
        LinkedControls = <
          item
          end>
      end
    end
    object JvPanel3: TJvPanel
      Left = 0
      Top = 121
      Width = 1120
      Height = 544
      Margins.Left = 10
      Margins.Top = 0
      Margins.Right = 10
      Margins.Bottom = 10
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 1
      ExplicitWidth = 1026
      object grdPruef: TJvDBUltimGrid
        Left = 0
        Top = 0
        Width = 1120
        Height = 500
        Align = alClient
        BorderStyle = bsNone
        DataSource = srcPruef
        PopupMenu = JvPopupMenu1
        TabOrder = 0
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -11
        TitleFont.Name = 'Tahoma'
        TitleFont.Style = []
        OnDrawColumnCell = grdPruefDrawColumnCell
        OnTitleClick = grdPruefTitleClick
        BevelInner = bvNone
        SelectColumnsDialogStrings.Caption = 'Select columns'
        SelectColumnsDialogStrings.OK = '&OK'
        SelectColumnsDialogStrings.NoSelectionWarning = 'At least one column must be visible!'
        EditControls = <>
        RowsHeight = 17
        TitleRowHeight = 17
        OnCheckIfBooleanField = grdPruefCheckIfBooleanField
        Columns = <
          item
            Expanded = False
            FieldName = 'PI'
            ReadOnly = True
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'Analyseart'
            ReadOnly = True
            Title.Caption = 'Analyse-Nr.'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'AnalyseName'
            ReadOnly = True
            Title.Caption = 'Analyse-Name'
            Width = 200
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'PbNr'
            ReadOnly = True
            Title.Caption = 'PB-Nr.'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'PB_Datum'
            ReadOnly = True
            Title.Caption = 'PB-Datum'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'PaNr'
            ReadOnly = True
            Title.Caption = 'PA-Nr.'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'KundeNummer'
            ReadOnly = True
            Title.Caption = 'Kunde-Nr'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'KundeName1'
            ReadOnly = True
            Title.Caption = 'Firma'
            Width = 200
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'Status'
            ReadOnly = True
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'Ok'
            Title.Caption = 'Ausw'#228'hlen'
            Width = 55
            Visible = True
          end>
      end
      object JvDBNavigator1: TJvDBNavigator
        Left = 0
        Top = 500
        Width = 1120
        Height = 25
        DataSource = srcPruef
        VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast]
        Align = alBottom
        Kind = dbnHorizontal
        TabOrder = 1
        ExplicitWidth = 1026
      end
      object JvStatusBar1: TJvStatusBar
        Left = 0
        Top = 525
        Width = 1120
        Height = 19
        Panels = <
          item
            Width = 100
          end>
        ExplicitWidth = 1026
      end
    end
  end
  object srcPruef: TJvDataSource
    DataSet = LadisDB.mtPruef
    OnDataChange = srcPruefDataChange
    Left = 304
    Top = 240
  end
  object BindScopeDB1: TBindScopeDB
    DataSource = srcPruef
    Left = 512
    Top = 192
  end
  object BindingsList1: TBindingsList
    Methods = <>
    OutputConverters = <>
    UseAppManager = True
    Left = 608
    Top = 184
    object cmbPI_Bind: TBindList
      Category = 'Listen'
      ControlComponent = cmbPI
      SourceComponent = BindScopeDB1
      FormatExpressions = <
        item
          ControlExpression = 'Text'
          SourceExpression = 'PI.AsString'
        end>
      FormatControlExpressions = <>
      ClearControlExpressions = <>
      AutoFill = False
    end
    object cmbPB_Bind: TBindList
      Category = 'Listen'
      ControlComponent = cmbPB
      SourceComponent = BindScopeDB1
      FormatExpressions = <
        item
          ControlExpression = 'Text'
          SourceExpression = 'PbNr.AsString'
        end>
      FormatControlExpressions = <>
      ClearControlExpressions = <>
    end
    object cmbPaNr_Bind: TBindList
      Category = 'Listen'
      ControlComponent = cmbPaNr
      SourceComponent = BindScopeDB1
      FormatExpressions = <
        item
          ControlExpression = 'Text'
          SourceExpression = 'PaNr.AsString'
        end>
      FormatControlExpressions = <>
      ClearControlExpressions = <>
    end
    object cmbAnalyseNr_Bind: TBindList
      Category = 'Listen'
      ControlComponent = cmbAnalyseNr
      SourceComponent = BindScopeDB1
      FormatExpressions = <
        item
          ControlExpression = 'Text'
          SourceExpression = 'Analyseart.AsString'
        end>
      FormatControlExpressions = <>
      ClearControlExpressions = <>
    end
    object cmbAnalyseName_Bind: TBindList
      Category = 'Listen'
      ControlComponent = cmbAnalyseName
      SourceComponent = BindScopeDB1
      FormatExpressions = <
        item
          ControlExpression = 'Text'
          SourceExpression = 'AnalyseName.AsString'
        end>
      FormatControlExpressions = <>
      ClearControlExpressions = <>
    end
    object cmbPBDatum_Bind: TBindList
      Category = 'Listen'
      ControlComponent = cmbPbDatum
      SourceComponent = BindScopeDB1
      FormatExpressions = <
        item
          ControlExpression = 'Text'
          SourceExpression = 'FormatDateTime('#39'dd.mm.yyyy'#39',PB_Datum.AsDateTime)'
        end>
      FormatControlExpressions = <>
      ClearControlExpressions = <>
    end
    object cmbKundeNr_Bind: TBindList
      Category = 'Listen'
      ControlComponent = cmbKundeNr
      SourceComponent = BindScopeDB1
      FormatExpressions = <
        item
          ControlExpression = 'Text'
          SourceExpression = 'KundeNummer.AsString'
        end>
      FormatControlExpressions = <>
      ClearControlExpressions = <>
    end
    object cmbKundeName_Bind: TBindList
      Category = 'Listen'
      ControlComponent = cmbKundeName
      SourceComponent = BindScopeDB1
      FormatExpressions = <
        item
          ControlExpression = 'Text'
          SourceExpression = 'KundeName1'#13#10'.AsString'
        end>
      FormatControlExpressions = <>
      ClearControlExpressions = <>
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
      Caption = 'PI '#246'ffnen'
      OnClick = mnPIoeffnenClick
    end
    object mnAnalyseoeffnen: TMenuItem
      Caption = 'Analyse '#246'ffnen'
      OnClick = mnAnalyseoeffnenClick
    end
    object mnKundeOeffnen: TMenuItem
      Caption = 'Kunde '#246'ffnen'
      OnClick = mnKundeOeffnenClick
    end
  end
end
