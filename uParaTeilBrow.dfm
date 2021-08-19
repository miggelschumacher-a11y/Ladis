object ParaTeilBrow: TParaTeilBrow
  Left = 0
  Top = 0
  Caption = 'Ladis-Parameter '
  ClientHeight = 580
  ClientWidth = 964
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
  object Panel1: TPanel
    AlignWithMargins = True
    Left = 10
    Top = 0
    Width = 944
    Height = 570
    Margins.Left = 10
    Margins.Top = 0
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object Panel2: TPanel
      Left = 0
      Top = 0
      Width = 944
      Height = 39
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 0
      object Label1: TLabel
        Left = 354
        Top = 16
        Width = 88
        Height = 13
        Caption = 'Bezeichnung-Filter'
      end
      object Label2: TLabel
        Left = 136
        Top = 16
        Width = 92
        Height = 13
        Caption = 'Analyse/Liste-Filter'
      end
      object Button1: TButton
        Left = 0
        Top = 8
        Width = 129
        Height = 25
        Caption = 'Auswahl '#252'bernehmen'
        TabOrder = 0
        OnClick = Button1Click
      end
      object edBezFilter: TEdit
        Left = 446
        Top = 13
        Width = 121
        Height = 21
        TabOrder = 2
        OnChange = edBezFilterChange
      end
      object edAnalyseListeFilter: TJvEdit
        Left = 229
        Top = 12
        Width = 121
        Height = 21
        TabOrder = 1
        OnChange = edBezFilterChange
      end
    end
    object Panel3: TPanel
      Left = 0
      Top = 39
      Width = 944
      Height = 531
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 1
      object grdPara: TJvDBGrid
        Left = 0
        Top = 0
        Width = 944
        Height = 531
        Align = alClient
        DataSource = srcPara
        Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgAlwaysShowSelection, dgCancelOnExit, dgMultiSelect, dgTitleClick, dgTitleHotTrack]
        TabOrder = 0
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -11
        TitleFont.Name = 'Tahoma'
        TitleFont.Style = []
        MultiSelect = True
        SelectColumnsDialogStrings.Caption = 'Select columns'
        SelectColumnsDialogStrings.OK = '&OK'
        SelectColumnsDialogStrings.NoSelectionWarning = 'At least one column must be visible!'
        EditControls = <>
        RowsHeight = 17
        TitleRowHeight = 17
        Columns = <
          item
            Expanded = False
            FieldName = 'HerkunftNr'
            Title.Caption = 'Nr. Analyse/Liste'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'HerkunftBez'
            Title.Caption = 'Bez. Analyse/Liste'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'BezeichnungD'
            Title.Caption = 'Bezeichnung'
            Width = 200
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'MaxWertGruen'
            Title.Caption = 'bis-gr'#252'n'
            Width = 70
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'MaxWertGelb'
            Title.Caption = 'bis-gelb'
            Width = 70
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'MaxWertNn'
            Title.Caption = '0- n. n.'
            Width = 70
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'MaxWertNb'
            Title.Caption = '0- n. b.'
            Width = 70
            Visible = True
          end>
      end
    end
  end
  object srcPara: TDataSource
    Left = 352
    Top = 232
  end
end
