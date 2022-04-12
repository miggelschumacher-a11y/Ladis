object PruefBrow: TPruefBrow
  Left = 0
  Top = 0
  Caption = 'Pr'#252'f-Auftr'#228'ge'
  ClientHeight = 675
  ClientWidth = 1140
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  Menu = MainMenu1
  OldCreateOrder = False
  Position = poScreenCenter
  OnClose = FormClose
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object pnMain: TJvPanel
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
    object JvPanel2: TJvPanel
      Left = 0
      Top = 0
      Width = 1120
      Height = 129
      Margins.Left = 10
      Margins.Top = 0
      Margins.Right = 10
      Margins.Bottom = 10
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 0
      object Label8: TLabel
        Left = 359
        Top = 104
        Width = 18
        Height = 13
        Caption = 'Von'
      end
      object Label9: TLabel
        Left = 504
        Top = 104
        Width = 13
        Height = 13
        Caption = 'Bis'
      end
      object Label1: TLabel
        Left = 9
        Top = 104
        Width = 23
        Height = 13
        Caption = 'Scan'
      end
      object btnLoad: TButton
        Left = 212
        Top = 96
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
          Left = 488
          Top = 43
          Width = 145
          Height = 21
          Style = csDropDownList
          Sorted = True
          TabOrder = 5
          OnChange = cmbPIChange
        end
        object cmbAnalyseNr: TJvComboBox
          Left = 488
          Top = 18
          Width = 145
          Height = 21
          Style = csDropDownList
          Sorted = True
          TabOrder = 4
          OnChange = cmbPIChange
        end
        object cmbKundeName: TJvComboBox
          Left = 712
          Top = 43
          Width = 145
          Height = 21
          AutoComplete = False
          Style = csDropDownList
          Sorted = True
          TabOrder = 7
          OnChange = cmbPIChange
        end
        object cmbKundeNr: TJvComboBox
          Left = 712
          Top = 18
          Width = 145
          Height = 21
          Style = csDropDownList
          Sorted = True
          TabOrder = 6
          OnChange = cmbPIChange
        end
        object cmbPaNr: TJvComboBox
          Left = 260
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
          Left = 260
          Top = 43
          Width = 145
          Height = 21
          Style = csDropDownList
          Sorted = True
          TabOrder = 3
          OnChange = cmbPIChange
          Items.Strings = (
            '')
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
          Hint = 'Filter zur'#252'cksetzen'
          Caption = 'PI'
          ParentShowHint = False
          ShowHint = True
          TabOrder = 9
          OnClick = Button1Click
        end
        object Button2: TButton
          Left = 6
          Top = 42
          Width = 47
          Height = 23
          Hint = 'Filter zur'#252'cksetzen'
          Caption = 'PB'
          ParentShowHint = False
          ShowHint = True
          TabOrder = 10
          OnClick = Button2Click
        end
        object cmbStatus: TJvComboBox
          Left = 921
          Top = 18
          Width = 145
          Height = 21
          Style = csDropDownList
          TabOrder = 11
          OnChange = cmbPIChange
        end
        object Button3: TButton
          Left = 201
          Top = 17
          Width = 58
          Height = 23
          Hint = 'Filter zur'#252'cksetzen'
          Caption = 'Pa-Nr'
          ParentShowHint = False
          ShowHint = True
          TabOrder = 12
          OnClick = Button3Click
        end
        object Button4: TButton
          Left = 201
          Top = 42
          Width = 58
          Height = 23
          Hint = 'Filter zur'#252'cksetzen'
          Caption = 'PB-Datum'
          ParentShowHint = False
          ShowHint = True
          TabOrder = 13
          OnClick = Button4Click
        end
        object Button5: TButton
          Left = 408
          Top = 17
          Width = 79
          Height = 23
          Hint = 'Filter zur'#252'cksetzen'
          Caption = 'Analyse-Nr.'
          ParentShowHint = False
          ShowHint = True
          TabOrder = 14
          OnClick = Button5Click
        end
        object Button6: TButton
          Left = 408
          Top = 42
          Width = 79
          Height = 23
          Hint = 'Filter zur'#252'cksetzen'
          Caption = 'Analyse-Name'
          ParentShowHint = False
          ShowHint = True
          TabOrder = 15
          OnClick = Button6Click
        end
        object Button7: TButton
          Left = 636
          Top = 17
          Width = 75
          Height = 23
          Hint = 'Filter zur'#252'cksetzen'
          Caption = 'Kunde-Nr.'
          ParentShowHint = False
          ShowHint = True
          TabOrder = 16
          OnClick = Button7Click
        end
        object Button8: TButton
          Left = 636
          Top = 42
          Width = 75
          Height = 23
          Hint = 'Filter zur'#252'cksetzen'
          Caption = 'Kunde-Name'
          ParentShowHint = False
          ShowHint = True
          TabOrder = 17
          OnClick = Button8Click
        end
        object Button9: TButton
          Left = 860
          Top = 17
          Width = 60
          Height = 23
          Hint = 'Filter zur'#252'cksetzen'
          Caption = 'Status'
          ParentShowHint = False
          ShowHint = True
          TabOrder = 18
          OnClick = Button9Click
        end
        object cmbAuswahl: TJvComboBox
          Left = 921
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
          Left = 860
          Top = 42
          Width = 60
          Height = 23
          Hint = 'Filter zur'#252'cksetzen'
          Caption = 'Ausw'#228'hlen'
          ParentShowHint = False
          ShowHint = True
          TabOrder = 20
          OnClick = Button10Click
        end
      end
      object cmbVonDatum: TJvDateTimePicker
        Left = 383
        Top = 98
        Width = 113
        Height = 21
        Date = 44657.353979108800000000
        Time = 44657.353979108800000000
        TabOrder = 2
        OnExit = cmbBisDatumExit
        DropDownDate = 44657.000000000000000000
      end
      object cmbBisDatum: TJvDateTimePicker
        Left = 522
        Top = 98
        Width = 113
        Height = 21
        Date = 44657.353992858800000000
        Time = 44657.353992858800000000
        TabOrder = 3
        OnExit = cmbBisDatumExit
        DropDownDate = 44657.000000000000000000
      end
      object chbNurLaufende: TJvCheckBox
        Left = 641
        Top = 102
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
      object Button11: TButton
        Left = 732
        Top = 96
        Width = 145
        Height = 25
        Hint = 'Daten werden nicht von der Festplatte gel'#246'scht!'
        Caption = 'Daten aus Ansicht l'#246'schen'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 5
        OnClick = Button11Click
      end
      object Button12: TButton
        Left = 877
        Top = 96
        Width = 80
        Height = 25
        Caption = 'Alle Ausw'#228'hlen'
        TabOrder = 6
        OnClick = Button12Click
      end
      object Button13: TButton
        Left = 957
        Top = 96
        Width = 80
        Height = 25
        Caption = 'Alle Abw'#228'hlen'
        TabOrder = 7
        OnClick = Button13Click
      end
    end
    object JvPanel3: TJvPanel
      Left = 0
      Top = 129
      Width = 1120
      Height = 536
      Margins.Left = 10
      Margins.Top = 0
      Margins.Right = 10
      Margins.Bottom = 10
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 1
      ExplicitTop = 135
      ExplicitHeight = 530
      object grdPruef: TJvDBUltimGrid
        Left = 0
        Top = 0
        Width = 1120
        Height = 492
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
            Width = 64
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'PB_Datum'
            ReadOnly = True
            Title.Caption = 'PB-Datum'
            Width = 64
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
            Width = 60
            Visible = True
          end>
      end
      object JvDBNavigator1: TJvDBNavigator
        Left = 0
        Top = 492
        Width = 1120
        Height = 25
        DataSource = srcPruef
        VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast]
        Align = alBottom
        Kind = dbnHorizontal
        TabOrder = 1
        ExplicitTop = 486
      end
      object JvStatusBar1: TJvStatusBar
        Left = 0
        Top = 517
        Width = 1120
        Height = 19
        Panels = <
          item
            Width = 100
          end>
        ExplicitTop = 511
      end
    end
    object edScanPI: TJvEdit
      AlignWithMargins = True
      Left = 40
      Top = 100
      Width = 164
      Height = 19
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      BevelInner = bvNone
      BevelOuter = bvNone
      EmptyValue = 'Hier scannen'
      EmptyFontColor = clMedGray
      Flat = True
      ParentFlat = False
      BorderStyle = bsNone
      Color = clMoneyGreen
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clBlack
      Font.Height = -13
      Font.Name = 'Tahoma'
      Font.Style = []
      MaxLength = 14
      ParentFont = False
      TabOrder = 2
      OnEnter = edScanPIEnter
      OnKeyDown = edScanPIKeyDown
      NumbersOnly = True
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
          SourceExpression = 'PI.Text'
        end>
      FormatControlExpressions = <>
      ClearControlExpressions = <>
      AutoFill = False
      BufferCount = 1000000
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
          SourceExpression = 'PB_Datum.AsString'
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
  object MainMenu1: TMainMenu
    Left = 520
    Top = 264
    object Aktion1: TMenuItem
      Caption = 'Aktion'
      object PBinPortal1: TMenuItem
        Caption = 'PB in Portal'
        OnClick = PBinPortal1Click
      end
    end
  end
end
