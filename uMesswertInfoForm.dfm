object MesswertInfoForm: TMesswertInfoForm
  Left = 0
  Top = 0
  Caption = 'Messwert-Import-Info'
  ClientHeight = 692
  ClientWidth = 525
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
    Width = 505
    Height = 672
    Margins.Left = 10
    Margins.Top = 10
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object grdMesswerte: TJvDBGrid
      Left = 0
      Top = 25
      Width = 505
      Height = 622
      Hint = 'Doppelklick oder RETURN '#246'ffnet Probe'
      Align = alClient
      BorderStyle = bsNone
      DataSource = srcMesswerte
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
      OnDblClick = grdMesswerteDblClick
      OnKeyDown = grdMesswerteKeyDown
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
          FieldName = 'ID'
          Title.Caption = 'DB-ID'
          Width = 65
          Visible = True
        end>
    end
    object JvDBNavigator1: TJvDBNavigator
      Left = 0
      Top = 647
      Width = 505
      Height = 25
      DataSource = srcMesswerte
      VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast, nbRefresh]
      Align = alBottom
      Kind = dbnHorizontal
      TabOrder = 1
      BeforeAction = JvDBNavigator1BeforeAction
    end
    object JvPanel2: TJvPanel
      Left = 0
      Top = 0
      Width = 505
      Height = 25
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
      object edPiFilter: TJvEdit
        Left = 41
        Top = 0
        Width = 75
        Height = 21
        EmptyValue = 'PI'
        TabOrder = 0
        OnChange = edPiFilterChange
      end
    end
  end
  object srcMesswerte: TJvDataSource
    Left = 168
    Top = 200
  end
  object TimerMesswerte: TJvTimer
    Enabled = False
    Interval = 300000
    OnTimer = TimerMesswerteTimer
    Left = 160
    Top = 272
  end
end
