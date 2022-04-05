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
      Height = 153
      Margins.Left = 10
      Margins.Top = 0
      Margins.Right = 10
      Margins.Bottom = 10
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 0
      object PI: TLabel
        Left = 16
        Top = 24
        Width = 10
        Height = 13
        Caption = 'PI'
      end
      object Label1: TLabel
        Left = 16
        Top = 50
        Width = 12
        Height = 13
        Caption = 'PB'
      end
      object Label2: TLabel
        Left = 399
        Top = 25
        Width = 57
        Height = 13
        Caption = 'Analyse-Nr.'
      end
      object Label3: TLabel
        Left = 399
        Top = 47
        Width = 69
        Height = 13
        Caption = 'Analyse-Name'
      end
      object Label4: TLabel
        Left = 192
        Top = 50
        Width = 47
        Height = 13
        Caption = 'PB-Datum'
      end
      object Label5: TLabel
        Left = 192
        Top = 24
        Width = 32
        Height = 13
        Caption = 'PA-Nr.'
      end
      object Label6: TLabel
        Left = 625
        Top = 25
        Width = 49
        Height = 13
        Caption = 'Kunde-Nr.'
      end
      object Label7: TLabel
        Left = 625
        Top = 50
        Width = 61
        Height = 13
        Caption = 'Kunde-Name'
      end
      object cmbPB: TJvComboBox
        Left = 33
        Top = 44
        Width = 145
        Height = 21
        Style = csDropDownList
        Sorted = True
        TabOrder = 0
        Items.Strings = (
          '')
      end
      object cmbPI: TJvComboBox
        Left = 33
        Top = 21
        Width = 145
        Height = 21
        Style = csDropDownList
        Sorted = True
        TabOrder = 1
      end
      object cmbAnalyseNr: TJvComboBox
        Left = 474
        Top = 21
        Width = 145
        Height = 21
        Style = csDropDownList
        Sorted = True
        TabOrder = 2
        Items.Strings = (
          '')
      end
      object cmbAnalyseName: TJvComboBox
        Left = 474
        Top = 44
        Width = 145
        Height = 21
        Style = csDropDownList
        Sorted = True
        TabOrder = 3
      end
      object JvComboBox1: TJvComboBox
        Left = 245
        Top = 44
        Width = 145
        Height = 21
        Style = csDropDownList
        Sorted = True
        TabOrder = 4
        Items.Strings = (
          '')
      end
      object JvComboBox3: TJvComboBox
        Left = 245
        Top = 21
        Width = 145
        Height = 21
        Style = csDropDownList
        Sorted = True
        TabOrder = 5
        Items.Strings = (
          '')
      end
      object cmbKundeNr: TJvComboBox
        Left = 692
        Top = 21
        Width = 145
        Height = 21
        Style = csDropDownList
        Sorted = True
        TabOrder = 6
        Items.Strings = (
          '')
      end
      object cmbKundeName: TJvComboBox
        Left = 692
        Top = 44
        Width = 145
        Height = 21
        Style = csDropDownList
        Sorted = True
        TabOrder = 7
        Items.Strings = (
          '')
      end
    end
    object JvPanel3: TJvPanel
      Left = 0
      Top = 153
      Width = 1026
      Height = 512
      Margins.Left = 10
      Margins.Top = 0
      Margins.Right = 10
      Margins.Bottom = 10
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 1
      object grdPruef: TJvDBUltimGrid
        Left = 0
        Top = 0
        Width = 1026
        Height = 512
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
        BevelInner = bvNone
        SelectColumnsDialogStrings.Caption = 'Select columns'
        SelectColumnsDialogStrings.OK = '&OK'
        SelectColumnsDialogStrings.NoSelectionWarning = 'At least one column must be visible!'
        EditControls = <>
        RowsHeight = 17
        TitleRowHeight = 17
        SortWith = swFields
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
    end
  end
  object srcPruef: TJvDataSource
    DataSet = LadisDB.mtPruef
    Left = 440
    Top = 288
  end
  object BindScopeDB1: TBindScopeDB
    DataSource = srcPruef
    Left = 464
    Top = 72
  end
  object BindingsList1: TBindingsList
    Methods = <>
    OutputConverters = <>
    UseAppManager = True
    Left = 544
    Top = 72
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
  end
end
