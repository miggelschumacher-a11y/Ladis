object PruefBrow: TPruefBrow
  Left = 0
  Top = 0
  Caption = 'PruefBrow'
  ClientHeight = 675
  ClientWidth = 1046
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
    Width = 1026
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
      Width = 1026
      Height = 105
      Margins.Left = 10
      Margins.Top = 0
      Margins.Right = 10
      Margins.Bottom = 10
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 0
      object PI: TLabel
        Left = 1
        Top = 9
        Width = 10
        Height = 13
        Caption = 'PI'
      end
      object Label1: TLabel
        Left = 1
        Top = 35
        Width = 12
        Height = 13
        Caption = 'PB'
      end
      object Label2: TLabel
        Left = 384
        Top = 10
        Width = 57
        Height = 13
        Caption = 'Analyse-Nr.'
      end
      object Label3: TLabel
        Left = 384
        Top = 32
        Width = 69
        Height = 13
        Caption = 'Analyse-Name'
      end
      object Label4: TLabel
        Left = 177
        Top = 35
        Width = 47
        Height = 13
        Caption = 'PB-Datum'
      end
      object Label5: TLabel
        Left = 177
        Top = 9
        Width = 32
        Height = 13
        Caption = 'PA-Nr.'
      end
      object Label6: TLabel
        Left = 610
        Top = 10
        Width = 49
        Height = 13
        Caption = 'Kunde-Nr.'
      end
      object Label7: TLabel
        Left = 610
        Top = 35
        Width = 61
        Height = 13
        Caption = 'Kunde-Name'
      end
      object Label8: TLabel
        Left = 177
        Top = 66
        Width = 21
        Height = 13
        Caption = 'Jahr'
      end
      object cmbPB: TJvComboBox
        Left = 18
        Top = 29
        Width = 145
        Height = 21
        Style = csDropDownList
        Sorted = True
        TabOrder = 0
      end
      object cmbPI: TJvComboBox
        Left = 18
        Top = 6
        Width = 145
        Height = 21
        Style = csDropDownList
        Sorted = True
        TabOrder = 1
      end
      object cmbAnalyseNr: TJvComboBox
        Left = 459
        Top = 6
        Width = 145
        Height = 21
        Style = csDropDownList
        Sorted = True
        TabOrder = 2
      end
      object cmbAnalyseName: TJvComboBox
        Left = 459
        Top = 29
        Width = 145
        Height = 21
        Style = csDropDownList
        Sorted = True
        TabOrder = 3
      end
      object cmbPbDatum: TJvComboBox
        Left = 230
        Top = 29
        Width = 145
        Height = 21
        Style = csDropDownList
        Sorted = True
        TabOrder = 4
      end
      object cmbPaNr: TJvComboBox
        Left = 230
        Top = 6
        Width = 145
        Height = 21
        Style = csDropDownList
        Sorted = True
        TabOrder = 5
      end
      object cmbKundeNr: TJvComboBox
        Left = 677
        Top = 6
        Width = 145
        Height = 21
        Style = csDropDownList
        Sorted = True
        TabOrder = 6
      end
      object cmbKundeName: TJvComboBox
        Left = 677
        Top = 29
        Width = 145
        Height = 21
        Style = csDropDownList
        Sorted = True
        TabOrder = 7
      end
      object Button1: TButton
        Left = 18
        Top = 56
        Width = 145
        Height = 25
        Caption = 'Daten laden'
        TabOrder = 8
        OnClick = Button1Click
      end
      object cmbJahr: TJvComboBox
        Left = 230
        Top = 60
        Width = 145
        Height = 21
        Style = csDropDownList
        Sorted = True
        TabOrder = 9
      end
    end
    object JvPanel3: TJvPanel
      Left = 0
      Top = 105
      Width = 1026
      Height = 560
      Margins.Left = 10
      Margins.Top = 0
      Margins.Right = 10
      Margins.Bottom = 10
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 1
      ExplicitTop = 153
      ExplicitHeight = 512
      object grdPruef: TJvDBUltimGrid
        Left = 0
        Top = 0
        Width = 1026
        Height = 516
        Align = alClient
        BorderStyle = bsNone
        DataSource = srcPruef
        Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgConfirmDelete, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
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
        Columns = <
          item
            Expanded = False
            FieldName = 'PI'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'Analyseart'
            Title.Caption = 'Analyse-Nr.'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'AnalyseName'
            Title.Caption = 'Analyse-Name'
            Width = 200
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'PbNr'
            Title.Caption = 'PB-Nr.'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'PB_Datum'
            Title.Caption = 'PB-Datum'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'PaNr'
            Title.Caption = 'PA-Nr.'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'KundeNummer'
            Title.Caption = 'Kunde-Nr'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'KundeName1'
            Title.Caption = 'Firma'
            Width = 200
            Visible = True
          end>
      end
      object JvDBNavigator1: TJvDBNavigator
        Left = 0
        Top = 516
        Width = 1026
        Height = 25
        DataSource = srcPruef
        VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast]
        Align = alBottom
        Kind = dbnHorizontal
        TabOrder = 1
        ExplicitLeft = 18
        ExplicitTop = 471
      end
      object JvStatusBar1: TJvStatusBar
        Left = 0
        Top = 541
        Width = 1026
        Height = 19
        Panels = <
          item
            Width = 100
          end>
        ExplicitLeft = -16
        ExplicitTop = 540
      end
    end
  end
  object srcPruef: TJvDataSource
    DataSet = LadisDB.mtPruef
    OnDataChange = srcPruefDataChange
    Left = 440
    Top = 288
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
          SourceExpression = 'FormatDateTime('#39'yyyy.mm.dd'#39',PB_Datum.AsDateTime)'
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
end
