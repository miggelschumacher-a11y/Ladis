object PA_InfoForm: TPA_InfoForm
  Left = 0
  Top = 0
  Caption = 'PA-Info'
  ClientHeight = 518
  ClientWidth = 1394
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  Position = poScreenCenter
  OnClose = FormClose
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnShow = FormShow
  TextHeight = 13
  object JvPanel1: TJvPanel
    AlignWithMargins = True
    Left = 10
    Top = 0
    Width = 1374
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
      Top = 97
      Width = 1374
      Height = 392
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
        Width = 1374
        Height = 392
        Margins.Left = 0
        Margins.Top = 0
        Margins.Right = 0
        Margins.Bottom = 0
        Align = alClient
        BevelOuter = bvNone
        TabOrder = 0
        object pnProbe: TJvPanel
          AlignWithMargins = True
          Left = 0
          Top = 0
          Width = 1374
          Height = 392
          Margins.Left = 0
          Margins.Top = 0
          Margins.Right = 0
          Margins.Bottom = 0
          Align = alClient
          BevelOuter = bvNone
          Padding.Left = 3
          TabOrder = 0
          object JvStatusBar3: TJvStatusBar
            Left = 3
            Top = 373
            Width = 1371
            Height = 19
            Panels = <>
            SimplePanel = True
          end
          object grdAnalyse: TJvDBUltimGrid
            Left = 3
            Top = 0
            Width = 1371
            Height = 348
            Hint = 'Doppelklick '#246'ffnet Analyse'
            Align = alClient
            BorderStyle = bsNone
            DataSource = srcProbenAnalyse
            ParentShowHint = False
            PopupMenu = PopupMenu3
            ShowHint = True
            TabOrder = 1
            TitleFont.Charset = DEFAULT_CHARSET
            TitleFont.Color = clWindowText
            TitleFont.Height = -11
            TitleFont.Name = 'Tahoma'
            TitleFont.Style = []
            OnDrawColumnCell = grdPADrawColumnCell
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
                FieldName = 'Exists'
                ReadOnly = True
                Title.Caption = 'PA-Exists'
                Width = 50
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
              end
              item
                Expanded = False
                FieldName = 'PAausFaktu'
                ReadOnly = True
                Title.Caption = 'PA-Faktu'
                Visible = True
              end
              item
                Expanded = False
                FieldName = 'NeuePA'
                Title.Caption = 'Neue PA'
                Visible = True
              end
              item
                Expanded = False
                FieldName = 'FaktuDatum'
                ReadOnly = True
                Width = 70
                Visible = True
              end
              item
                Expanded = False
                FieldName = 'FaktuPiDatum'
                ReadOnly = True
                Width = 70
                Visible = True
              end
              item
                Expanded = False
                FieldName = 'FaktuPaDatum'
                ReadOnly = True
                Width = 70
                Visible = True
              end
              item
                Expanded = False
                FieldName = 'ProbePIdatum'
                ReadOnly = True
                Width = 70
                Visible = True
              end
              item
                Expanded = False
                FieldName = 'PruefPIdatum'
                ReadOnly = True
                Width = 70
                Visible = True
              end
              item
                Expanded = False
                FieldName = 'PruefPBdatum'
                ReadOnly = True
                Width = 75
                Visible = True
              end>
          end
          object JvDBNavigator4: TJvDBNavigator
            Left = 3
            Top = 348
            Width = 1371
            Height = 25
            DataSource = srcProbenAnalyse
            VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast]
            Align = alBottom
            TabOrder = 2
          end
          object JvEdit1: TJvEdit
            Left = 752
            Top = -56
            Width = 121
            Height = 21
            TabOrder = 3
            Text = 'JvEdit1'
          end
        end
      end
    end
    object pnMitte: TJvPanel
      AlignWithMargins = True
      Left = 0
      Top = 0
      Width = 1374
      Height = 97
      Margins.Left = 0
      Margins.Top = 0
      Margins.Right = 0
      Margins.Bottom = 0
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 1
      object Label1: TLabel
        Left = 3
        Top = 72
        Width = 82
        Height = 13
        Caption = 'Allgemeiner Filter'
      end
      object Label4: TLabel
        Left = 246
        Top = 72
        Width = 87
        Height = 13
        Caption = 'PA-Nummer filtern'
      end
      object Label5: TLabel
        Left = 423
        Top = 72
        Width = 84
        Height = 13
        Caption = 'PI-Nummer filtern'
      end
      object cmbAllgemeinFilter: TJvComboBox
        Left = 89
        Top = 67
        Width = 147
        Height = 21
        Style = csDropDownList
        TabOrder = 0
        Text = ''
        OnChange = cmbAllgemeinFilterChange
        Items.Strings = (
          ''
          'PA existiert'
          'PA existiert nicht'
          'Nur Auswahl'
          'Nur nicht Ausw'#228'hlte')
      end
      object btnStart: TButton
        Left = 264
        Top = 29
        Width = 121
        Height = 25
        Caption = 'Hole Daten aus Ladis'
        TabOrder = 1
        OnClick = btnStartClick
      end
      object chbClearGrid: TCheckBox
        Left = 264
        Top = 8
        Width = 121
        Height = 17
        Caption = 'Grid-Daten entfernen'
        Checked = True
        State = cbChecked
        TabOrder = 2
      end
      object cmbPI_Filter: TJvComboBox
        Left = 512
        Top = 67
        Width = 145
        Height = 21
        Style = csDropDownList
        TabOrder = 3
        Text = ''
        OnChange = cmbPI_FilterChange
      end
      object cmbPA_Filter: TJvComboBox
        Left = 339
        Top = 67
        Width = 79
        Height = 21
        Style = csDropDownList
        TabOrder = 4
        Text = ''
        OnChange = cmbPA_FilterChange
      end
      object pgcPIoderPA: TJvPageControl
        Left = 0
        Top = 2
        Width = 262
        Height = 58
        ActivePage = TabSheet1
        TabOrder = 5
        object TabSheet1: TTabSheet
          Caption = 'PI'
          object Label2: TLabel
            Left = 5
            Top = 9
            Width = 31
            Height = 13
            Caption = 'Von PI'
          end
          object Label3: TLabel
            Left = 134
            Top = 9
            Width = 26
            Height = 13
            Caption = 'Bis PI'
          end
          object edVonPI: TJvEdit
            Left = 43
            Top = 6
            Width = 86
            Height = 21
            MaxLength = 10
            TabOrder = 0
            Text = ''
            NumbersOnly = True
          end
          object edBisPI: TJvEdit
            Left = 164
            Top = 6
            Width = 86
            Height = 21
            MaxLength = 10
            TabOrder = 1
            Text = ''
            NumbersOnly = True
          end
        end
        object TabSheet2: TTabSheet
          Caption = 'PA'
          ImageIndex = 1
          object Label6: TLabel
            Left = 3
            Top = 11
            Width = 34
            Height = 13
            Caption = 'Von PA'
          end
          object Label7: TLabel
            Left = 135
            Top = 11
            Width = 29
            Height = 13
            Caption = 'Bis PA'
          end
          object edVonPA: TJvEdit
            Left = 42
            Top = 6
            Width = 86
            Height = 21
            MaxLength = 7
            TabOrder = 0
            Text = ''
            NumbersOnly = True
          end
          object edBisPA: TJvEdit
            Left = 166
            Top = 6
            Width = 86
            Height = 21
            MaxLength = 7
            TabOrder = 1
            Text = ''
            NumbersOnly = True
          end
        end
      end
    end
    object JvStatusBar1: TJvStatusBar
      Left = 0
      Top = 489
      Width = 1374
      Height = 19
      Panels = <>
      SimplePanel = True
    end
  end
  object srcProbenAnalyse: TJvDataSource
    OnDataSetScrolled = srcProbenAnalyseDataSetScrolled
    Left = 344
    Top = 136
  end
  object PopupMenu3: TPopupMenu
    Left = 312
    Top = 208
    object Alleauswhlen1: TMenuItem
      Caption = 'Alle ausw'#228'hlen'
      OnClick = Alleauswhlen2Click
    end
    object Allenichtauswhlen1: TMenuItem
      Caption = 'Alle nicht ausw'#228'hlen'
      OnClick = Allenichtauswhlen2Click
    end
    object N1: TMenuItem
      Caption = '-'
    end
    object ffnePI1: TMenuItem
      Caption = #214'ffne PI'
      OnClick = OeffnePIClick
    end
    object ffnePIundAnalyse1: TMenuItem
      Caption = #214'ffne PI und Analyse '
      OnClick = mnShowProbenAnalyseClick
    end
    object N3: TMenuItem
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
      Caption = 'PA f'#252'r die Auswahl pr'#252'fen'
      OnClick = AlleselektiertenPAprfen1Click
    end
    object mnPAaendern: TMenuItem
      Caption = 'Die neue PA f'#252'r die Auswahl eintragen'
      OnClick = mnPAaendernClick
    end
  end
end
