object MesswertInfoForm: TMesswertInfoForm
  Left = 0
  Top = 0
  Caption = 'Messwert-Import-Info'
  ClientHeight = 692
  ClientWidth = 602
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  OnActivate = FormActivate
  OnClose = FormClose
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object JvPanel1: TJvPanel
    AlignWithMargins = True
    Left = 10
    Top = 10
    Width = 582
    Height = 672
    Margins.Left = 10
    Margins.Top = 10
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    ExplicitWidth = 505
    object grdImport: TJvDBGrid
      Left = 0
      Top = 29
      Width = 582
      Height = 618
      Hint = 'Doppelklick oder RETURN '#246'ffnet Probe'
      Align = alClient
      BorderStyle = bsNone
      DataSource = srcImport
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'Tahoma'
      Font.Style = []
      Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgConfirmDelete, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
      ParentFont = False
      ParentShowHint = False
      ReadOnly = True
      ShowHint = True
      TabOrder = 0
      TitleFont.Charset = DEFAULT_CHARSET
      TitleFont.Color = clWindowText
      TitleFont.Height = -11
      TitleFont.Name = 'Tahoma'
      TitleFont.Style = []
      OnDblClick = grdImportDblClick
      OnKeyDown = grdImportKeyDown
      AlternateRowColor = clInactiveBorder
      SelectColumnsDialogStrings.Caption = 'Select columns'
      SelectColumnsDialogStrings.OK = '&OK'
      SelectColumnsDialogStrings.NoSelectionWarning = 'At least one column must be visible!'
      CanDelete = False
      EditControls = <>
      RowsHeight = 17
      TitleRowHeight = 17
      Columns = <
        item
          Expanded = False
          FieldName = 'PIStr'
          Title.Caption = 'PI'
          Width = 70
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'AnalyseBez'
          Title.Caption = 'Analyse-Bez.'
          Width = 150
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'ULfd'
          Title.Caption = 'Lfd-Nr.'
          Width = 40
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'AngelegtAm'
          Title.Caption = 'Angelegt am'
          Width = 108
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'DruckZeitpunktPBS'
          Title.Caption = 'Druck PBG'
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'ID'
          Title.Caption = 'DB-ID'
          Width = 65
          Visible = True
        end>
    end
    object JvDBNavigator1: TJvDBNavigator
      Left = 0
      Top = 647
      Width = 582
      Height = 25
      DataSource = srcImport
      VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast, nbRefresh]
      Align = alBottom
      Kind = dbnHorizontal
      TabOrder = 1
      BeforeAction = JvDBNavigator1BeforeAction
      ExplicitWidth = 505
    end
    object JvPanel2: TJvPanel
      Left = 0
      Top = 0
      Width = 582
      Height = 29
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 2
      object Label1: TLabel
        Left = 0
        Top = 6
        Width = 38
        Height = 13
        Caption = 'PI-Filter'
      end
      object chbDruck_PBGoffen: TCheckBox
        Left = 167
        Top = 5
        Width = 121
        Height = 17
        Caption = 'Druck-PBG ist offen'
        TabOrder = 0
        OnClick = edPiFilterChange
      end
      object cmbPI: TJvComboBox
        Left = 40
        Top = 2
        Width = 121
        Height = 21
        Style = csDropDownList
        TabOrder = 1
      end
    end
  end
  object srcImport: TJvDataSource
    Left = 160
    Top = 200
  end
  object TimerMesswerte: TJvTimer
    Enabled = False
    Interval = 300000
    OnTimer = TimerMesswerteTimer
    Left = 160
    Top = 272
  end
  object BindingsList1: TBindingsList
    Methods = <>
    OutputConverters = <>
    UseAppManager = True
    Left = 296
    Top = 96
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
    end
  end
  object BindScopeDB1: TBindScopeDB
    DataSource = srcImport
    Left = 192
    Top = 96
  end
end
