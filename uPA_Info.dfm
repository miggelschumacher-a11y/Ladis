object PA_InfoForm: TPA_InfoForm
  Left = 0
  Top = 0
  Caption = 'PA-Info'
  ClientHeight = 518
  ClientWidth = 1380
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
    Width = 1360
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
      Width = 1360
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
        Width = 1360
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
          Width = 270
          Height = 475
          Margins.Left = 0
          Margins.Top = 0
          Margins.Right = 0
          Margins.Bottom = 0
          Align = alLeft
          BevelOuter = bvNone
          TabOrder = 0
          object grdPA: TJvDBUltimGrid
            AlignWithMargins = True
            Left = 0
            Top = 28
            Width = 267
            Height = 203
            Margins.Left = 0
            Margins.Top = 0
            Margins.Bottom = 0
            Align = alClient
            BorderStyle = bsNone
            DataSource = srcPA
            ParentShowHint = False
            ShowHint = True
            TabOrder = 0
            TitleFont.Charset = DEFAULT_CHARSET
            TitleFont.Color = clWindowText
            TitleFont.Height = -11
            TitleFont.Name = 'Tahoma'
            TitleFont.Style = []
            OnDrawColumnCell = grdPADrawColumnCell
            BevelInner = bvNone
            ShowTitleHint = True
            OnShowTitleHint = grdPAShowTitleHint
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
                FieldName = 'select'
                PopupMenu = PopupMenu3
                Title.Alignment = taCenter
                Title.Caption = 'Select'
                Width = 40
                Visible = True
              end
              item
                Expanded = False
                FieldName = 'PA'
                PopupMenu = PopupMenu3
                ReadOnly = True
                Width = 50
                Visible = True
              end
              item
                Expanded = False
                FieldName = 'NeuPA'
                PopupMenu = PopupMenu3
                Title.Caption = 'Neuer PA'
                Width = 50
                Visible = True
              end
              item
                Expanded = False
                FieldName = 'Exists'
                PopupMenu = PopupMenu3
                ReadOnly = True
                Title.Alignment = taCenter
                Width = 40
                Visible = True
              end
              item
                Expanded = False
                FieldName = 'InfoStatus'
                PopupMenu = PopupMenu3
                Title.Alignment = taCenter
                Title.Caption = '!'
                Width = 30
                Visible = True
              end>
          end
          object JvStatusBar4: TJvStatusBar
            Left = 0
            Top = 456
            Width = 270
            Height = 19
            Panels = <>
            SimplePanel = True
            ExplicitWidth = 345
          end
          object rloMemo: TJvRollOut
            Left = 0
            Top = 256
            Width = 270
            Height = 200
            Align = alBottom
            Caption = 'Info'
            TabOrder = 2
            ExplicitWidth = 345
            FAWidth = 145
            FAHeight = 200
            FCWidth = 22
            FCHeight = 22
            object DBMemo1: TDBMemo
              AlignWithMargins = True
              Left = 1
              Top = 24
              Width = 265
              Height = 172
              Margins.Left = 0
              Align = alClient
              BevelInner = bvNone
              BevelOuter = bvNone
              BorderStyle = bsNone
              DataField = 'Info'
              DataSource = srcPA
              TabOrder = 0
              ExplicitWidth = 340
            end
            object JvDBNavigator1: TJvDBNavigator
              Left = 56
              Top = -32
              Width = 240
              Height = 25
              Kind = dbnHorizontal
              TabOrder = 1
            end
          end
          object JvDBNavigator2: TJvDBNavigator
            Left = 0
            Top = 231
            Width = 270
            Height = 25
            DataSource = srcPA
            VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast]
            Align = alBottom
            Kind = dbnHorizontal
            TabOrder = 3
            ExplicitWidth = 345
          end
          object JvPanel4: TJvPanel
            AlignWithMargins = True
            Left = 0
            Top = 0
            Width = 270
            Height = 28
            Margins.Left = 0
            Margins.Top = 0
            Margins.Right = 0
            Margins.Bottom = 0
            Align = alTop
            BevelOuter = bvNone
            TabOrder = 4
            object Label4: TLabel
              Left = 1
              Top = 6
              Width = 50
              Height = 13
              Caption = 'PA suchen'
            end
          end
          object edPaSuche: TJvEdit
            Left = 57
            Top = 3
            Width = 72
            Height = 21
            MaxLength = 7
            TabOrder = 5
            Text = 'edPaSuche'
            OnChange = edPaSucheChange
            NumbersOnly = True
          end
        end
        object pnProbe: TJvPanel
          AlignWithMargins = True
          Left = 406
          Top = 0
          Width = 954
          Height = 475
          Margins.Left = 0
          Margins.Top = 0
          Margins.Right = 0
          Margins.Bottom = 0
          Align = alClient
          BevelOuter = bvNone
          Padding.Left = 3
          TabOrder = 1
          ExplicitLeft = 481
          ExplicitWidth = 879
          object JvStatusBar3: TJvStatusBar
            Left = 3
            Top = 456
            Width = 951
            Height = 19
            Panels = <>
            SimplePanel = True
            ExplicitWidth = 876
          end
          object grdAnalyse: TJvDBUltimGrid
            Left = 3
            Top = 0
            Width = 951
            Height = 431
            Hint = 'Doppelklick '#246'ffnet Analyse'
            Align = alClient
            BorderStyle = bsNone
            DataSource = srcProbenAnalyse
            ParentShowHint = False
            PopupMenu = PopupMenu1
            ShowHint = True
            TabOrder = 1
            TitleFont.Charset = DEFAULT_CHARSET
            TitleFont.Color = clWindowText
            TitleFont.Height = -11
            TitleFont.Name = 'Tahoma'
            TitleFont.Style = []
            OnDrawColumnCell = grdPADrawColumnCell
            OnDblClick = mnShowProbeClick
            BevelInner = bvNone
            ShowTitleHint = True
            OnShowTitleHint = grdAnalyseShowTitleHint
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
                FieldName = 'Select'
                Width = 40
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
                FieldName = 'AnalyseNr'
                ReadOnly = True
                Visible = True
              end
              item
                Expanded = False
                FieldName = 'AnalyseName'
                ReadOnly = True
                Width = 236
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
                FieldName = 'PB'
                ReadOnly = True
                Title.Caption = 'PB-PPA'
                Visible = True
              end
              item
                Expanded = False
                FieldName = 'PBmitVersionsNr'
                ReadOnly = True
                Title.Caption = 'PB-Pruef'
                Visible = True
              end
              item
                Expanded = False
                FieldName = 'PA'
                ReadOnly = True
                Title.Caption = 'PA-PPA'
                Visible = True
              end
              item
                Expanded = False
                FieldName = 'PAausPruef'
                ReadOnly = True
                Title.Caption = 'PA-Pruef'
                Visible = True
              end>
          end
          object JvDBNavigator4: TJvDBNavigator
            Left = 3
            Top = 431
            Width = 951
            Height = 25
            DataSource = srcProbenAnalyse
            VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast]
            Align = alBottom
            Kind = dbnHorizontal
            TabOrder = 2
            ExplicitWidth = 876
          end
        end
        object rolPI: TJvRollOut
          Left = 270
          Top = 0
          Width = 136
          Height = 475
          Align = alLeft
          Caption = 'PI'
          TabOrder = 2
          OnExpand = rolPIExpand
          OnCollapse = rolPICollapse
          ExplicitLeft = 345
          FAWidth = 145
          FAHeight = 475
          FCWidth = 22
          FCHeight = 22
          object JvStatusBar2: TJvStatusBar
            Left = 1
            Top = 455
            Width = 134
            Height = 19
            Panels = <>
            SimplePanel = True
          end
          object JvPanel3: TJvPanel
            AlignWithMargins = True
            Left = 1
            Top = 21
            Width = 134
            Height = 434
            Margins.Left = 0
            Margins.Top = 0
            Margins.Right = 0
            Margins.Bottom = 0
            Align = alClient
            BevelOuter = bvNone
            TabOrder = 1
            object JvDBNavigator3: TJvDBNavigator
              Left = 0
              Top = 409
              Width = 134
              Height = 25
              DataSource = srcPI
              VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast]
              Align = alBottom
              Kind = dbnHorizontal
              TabOrder = 0
            end
            object grdPI: TJvDBUltimGrid
              Left = 0
              Top = 0
              Width = 134
              Height = 409
              Align = alClient
              BorderStyle = bsNone
              DataSource = srcPI
              PopupMenu = PopupMenu2
              TabOrder = 1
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
                  FieldName = 'Select'
                  Visible = False
                end
                item
                  Expanded = False
                  FieldName = 'PI'
                  ReadOnly = True
                  Visible = True
                end>
            end
          end
        end
      end
    end
    object pnMitte: TJvPanel
      AlignWithMargins = True
      Left = 0
      Top = 0
      Width = 1360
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
        Width = 41
        Height = 13
        Caption = 'PA-Filter'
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
      object lbEinleseZeitpunkt: TLabel
        Left = 807
        Top = 12
        Width = 4
        Height = 16
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Tahoma'
        Font.Style = []
        ParentFont = False
      end
      object cmbPaFilter: TJvComboBox
        Left = 65
        Top = 6
        Width = 148
        Height = 21
        Style = csDropDownList
        TabOrder = 0
        Text = 'Kein Filter'
        OnChange = cmbPaFilterChange
        Items.Strings = (
          'Kein Filter'
          'PA existiert'
          'PA existiert nicht'
          'Nur Auswahl'
          'Nur nicht Ausw'#228'hlte')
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
      object chbClearGrid: TCheckBox
        Left = 670
        Top = 10
        Width = 121
        Height = 17
        Caption = 'Grid-Daten entfernen'
        Checked = True
        State = cbChecked
        TabOrder = 4
      end
    end
  end
  object srcProbenAnalyse: TJvDataSource
    Left = 344
    Top = 136
  end
  object srcPA: TJvDataSource
    OnDataSetScrolled = srcPADataSetScrolled
    Left = 272
    Top = 136
  end
  object srcPI: TJvDataSource
    OnDataSetScrolled = srcPIDataSetScrolled
    Left = 120
    Top = 144
  end
  object PopupMenu1: TPopupMenu
    Left = 544
    Top = 152
    object Alleauswhlen2: TMenuItem
      Caption = 'Alle ausw'#228'hlen'
      OnClick = Alleauswhlen2Click
    end
    object Allenichtauswhlen2: TMenuItem
      Caption = 'Alle nicht ausw'#228'hlen'
      OnClick = Allenichtauswhlen2Click
    end
    object N2: TMenuItem
      Caption = '-'
    end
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
      Caption = 'F'#252'r Ausgew'#228'hlte PA pr'#252'fen'
      OnClick = AlleselektiertenPAprfen1Click
    end
    object mnPAaendern: TMenuItem
      Caption = 'F'#252'r jede ausgew'#228'hlte Analyse die neue PA eintragen '
      OnClick = mnPAaendernClick
    end
  end
end
