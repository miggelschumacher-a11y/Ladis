object PbVersandForm: TPbVersandForm
  Left = 0
  Top = 0
  Caption = 'Pr'#252'fberichte versenden und abschliessen '
  ClientHeight = 911
  ClientWidth = 1434
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  KeyPreview = True
  Position = poScreenCenter
  OnClose = FormClose
  OnResize = FormResize
  OnShow = FormShow
  TextHeight = 13
  object JvPanel1: TJvPanel
    AlignWithMargins = True
    Left = 10
    Top = 0
    Width = 1414
    Height = 901
    Margins.Left = 10
    Margins.Top = 0
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object pnHeader: TJvPanel
      Left = 0
      Top = 0
      Width = 1414
      Height = 80
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 0
      object Label2: TLabel
        Left = 334
        Top = 15
        Width = 75
        Height = 16
        Caption = 'OUT-Ordner'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Tahoma'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object Label8: TLabel
        Left = 711
        Top = 37
        Width = 81
        Height = 16
        Caption = 'Template-DE'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Tahoma'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object Label9: TLabel
        Left = 334
        Top = 37
        Width = 93
        Height = 16
        Caption = 'Archiv-Ordner'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Tahoma'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object Label10: TLabel
        Left = 711
        Top = 15
        Width = 80
        Height = 16
        Caption = 'Template-EN'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Tahoma'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object btnAbschliessen: TJvBitBtn
        Left = 220
        Top = 20
        Width = 109
        Height = 25
        Caption = 'Abschliessen'
        TabOrder = 1
        OnClick = btnAbschliessenClick
      end
      object btnVersenden: TJvBitBtn
        Left = 111
        Top = 20
        Width = 109
        Height = 25
        Caption = 'Versenden'
        TabOrder = 2
        OnClick = btnVersendenClick
      end
      object edScanPI: TJvEdit
        AlignWithMargins = True
        Left = 1188
        Top = 12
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
        AutoSize = False
        BorderStyle = bsNone
        Color = clMoneyGreen
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clBlack
        Font.Height = -21
        Font.Name = 'Tahoma'
        Font.Style = [fsBold]
        MaxLength = 14
        ParentFont = False
        TabOrder = 3
        Text = ''
        Visible = False
        OnEnter = edScanPIEnter
        OnExit = edScanPIExit
        OnKeyDown = edScanPIKeyDown
        NumbersOnly = True
      end
      object btnOrdnerDurchSuchen: TButton
        Left = 2
        Top = 20
        Width = 109
        Height = 25
        Caption = 'Ordner durchsuchen'
        TabOrder = 0
        OnClick = btnOrdnerDurchSuchenClick
      end
      object btnTemplateDE: TJvBitBtn
        Left = 1126
        Top = 34
        Width = 21
        Height = 21
        Caption = '...'
        TabOrder = 4
        OnClick = btnTemplateDEClick
      end
      object edTemplateDE: TJvEdit
        Left = 793
        Top = 34
        Width = 332
        Height = 21
        EmptyValue = 'Kein Email-Template Deutsch gesetzt'
        TabOrder = 5
        Text = ''
        OnExit = edTemplateDEExit
      end
      object btnOutOrdner: TJvBitBtn
        Left = 680
        Top = 11
        Width = 21
        Height = 21
        Caption = '...'
        TabOrder = 6
        OnClick = btnOutOrdnerClick
      end
      object edOutOrdner: TJvEdit
        Left = 428
        Top = 11
        Width = 250
        Height = 21
        EmptyValue = 'Kein OUT-Ordner gesetzt'
        TabOrder = 7
        Text = ''
        OnExit = edOutOrdnerExit
      end
      object btnArchiv: TJvBitBtn
        Left = 680
        Top = 34
        Width = 21
        Height = 21
        Caption = '...'
        TabOrder = 8
        OnClick = btnArchivClick
      end
      object edArchiv: TJvEdit
        Left = 428
        Top = 34
        Width = 250
        Height = 21
        EmptyValue = 'Kein Archiv-Ordner gesetzt'
        TabOrder = 9
        Text = ''
        OnExit = edArchivExit
      end
      object edTemplateEN: TJvEdit
        Left = 794
        Top = 11
        Width = 332
        Height = 21
        EmptyValue = 'Kein Email-Template Englisch gesetzt'
        TabOrder = 10
        Text = ''
        OnExit = edTemplateENExit
      end
      object btnTemplateEN: TJvBitBtn
        Left = 1126
        Top = 11
        Width = 21
        Height = 21
        Caption = '...'
        TabOrder = 11
        OnClick = btnTemplateENClick
      end
      object btnZeigeFehler: TJvBitBtn
        Left = 2
        Top = 45
        Width = 109
        Height = 25
        Caption = 'Fehler-Form '#246'ffnen'
        TabOrder = 12
        OnClick = btnZeigeFehlerClick
      end
      object btnGenehmigt: TJvBitBtn
        Left = 111
        Top = 45
        Width = 109
        Height = 25
        Hint = 'Pr'#252'ft alle Genehmigungen der gelisteten Analysen'
        Caption = 'Genehmigung pr'#252'fen'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 13
        OnClick = btnGenehmigtClick
      end
    end
    object pnMain: TJvPanel
      Left = 0
      Top = 80
      Width = 1414
      Height = 821
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 1
      object Splitter: TJvSplitter
        Left = 932
        Top = 0
        Width = 5
        Height = 821
        Align = alRight
        Visible = False
        ExplicitLeft = 375
        ExplicitHeight = 503
      end
      object JvPanel5: TJvPanel
        AlignWithMargins = True
        Left = 0
        Top = 0
        Width = 929
        Height = 821
        Margins.Left = 0
        Margins.Top = 0
        Margins.Bottom = 0
        Align = alClient
        BevelOuter = bvNone
        Constraints.MinHeight = 150
        Constraints.MinWidth = 555
        TabOrder = 0
        object JvDBNavigator1: TJvDBNavigator
          Left = 0
          Top = 796
          Width = 929
          Height = 25
          DataSource = srcVersandMst
          VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast, nbPost]
          Align = alBottom
          TabOrder = 0
        end
        object JvGroupBox3: TJvGroupBox
          AlignWithMargins = True
          Left = 0
          Top = 10
          Width = 929
          Height = 88
          Margins.Left = 0
          Margins.Top = 10
          Margins.Right = 0
          Margins.Bottom = 5
          Align = alTop
          Caption = 'In Datei-Ergebnissen suchen'
          TabOrder = 1
          object Label4: TLabel
            Left = 12
            Top = 57
            Width = 90
            Height = 16
            Caption = 'Kunde suchen'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -13
            Font.Name = 'Tahoma'
            Font.Style = [fsBold]
            ParentFont = False
          end
          object Label1: TLabel
            Left = 12
            Top = 33
            Width = 84
            Height = 16
            Caption = 'Datei suchen'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -13
            Font.Name = 'Tahoma'
            Font.Style = [fsBold]
            ParentFont = False
          end
          object cmbKunde: TJvComboBox
            Left = 108
            Top = 52
            Width = 193
            Height = 21
            AutoDropDown = True
            DropDownCount = 32
            Sorted = True
            TabOrder = 0
            Text = ''
            OnChange = cmbKundeChange
            OnEnter = cmbKundeEnter
          end
          object cmbDatei: TJvComboBox
            Left = 108
            Top = 30
            Width = 193
            Height = 21
            AutoComplete = False
            AutoDropDown = True
            DropDownCount = 32
            Sorted = True
            TabOrder = 1
            Text = ''
            OnChange = edDateiChange
          end
        end
        object stbGrid: TJvStatusBar
          Left = 0
          Top = 777
          Width = 929
          Height = 19
          Panels = <>
          SimplePanel = True
        end
        object JvBitBtn2: TJvBitBtn
          Left = 305
          Top = 38
          Width = 75
          Height = 25
          Caption = 'Alle Ok'
          TabOrder = 3
          OnClick = JvBitBtn2Click
        end
        object JvBitBtn3: TJvBitBtn
          Left = 305
          Top = 63
          Width = 75
          Height = 25
          Caption = 'Alle nicht Ok'
          TabOrder = 4
          OnClick = JvBitBtn3Click
        end
        object JvBitBtn4: TJvBitBtn
          Left = 475
          Top = 38
          Width = 146
          Height = 25
          Caption = 'Alle eigene Mail'
          TabOrder = 5
          OnClick = JvBitBtn4Click
        end
        object JvBitBtn5: TJvBitBtn
          Left = 475
          Top = 63
          Width = 146
          Height = 25
          Caption = 'Alle in eine Mail pro Kunde'
          TabOrder = 6
          OnClick = JvBitBtn5Click
        end
        object btnAuswahlEigeneMail: TJvBitBtn
          Left = 621
          Top = 38
          Width = 163
          Height = 25
          Caption = 'Auswahl eigene Mail'
          TabOrder = 7
          OnClick = btnAuswahlEigeneMailClick
        end
        object btnAuswahlInEineMailProKunde: TJvBitBtn
          Left = 621
          Top = 63
          Width = 163
          Height = 25
          Caption = 'Auswahl in eine Mail pro Kunde'
          TabOrder = 8
          OnClick = btnAuswahlInEineMailProKundeClick
        end
        object btnAuswahlNichtOk: TJvBitBtn
          Left = 380
          Top = 63
          Width = 95
          Height = 25
          Caption = 'Auswahl nicht Ok'
          TabOrder = 9
          OnClick = btnAuswahlNichtOkClick
        end
        object btnAuswahlOk: TJvBitBtn
          Left = 380
          Top = 38
          Width = 95
          Height = 25
          Caption = 'Auswahl Ok'
          TabOrder = 10
          OnClick = btnAuswahlOkClick
        end
        object JvPanel2: TJvPanel
          Left = 0
          Top = 103
          Width = 929
          Height = 674
          Align = alClient
          BevelOuter = bvNone
          TabOrder = 11
          object grdDatei: TJvDBGrid
            AlignWithMargins = True
            Left = 3
            Top = 3
            Width = 923
            Height = 668
            Align = alClient
            BorderStyle = bsNone
            DataSource = srcVersandMst
            ParentShowHint = False
            PopupMenu = popDatei
            ShowHint = True
            TabOrder = 0
            TitleFont.Charset = DEFAULT_CHARSET
            TitleFont.Color = clWindowText
            TitleFont.Height = -11
            TitleFont.Name = 'Tahoma'
            TitleFont.Style = []
            OnDrawColumnCell = grdDateiDrawColumnCell
            OnKeyDown = grdDateiKeyDown
            OnKeyUp = grdDateiKeyUp
            OnMouseMove = grdDateiMouseMove
            AutoAppend = False
            OnGetCellProps = grdDateiGetCellProps
            BevelInner = bvNone
            BevelOuter = bvNone
            SelectColumnsDialogStrings.Caption = 'Select columns'
            SelectColumnsDialogStrings.OK = '&OK'
            SelectColumnsDialogStrings.NoSelectionWarning = 'At least one column must be visible!'
            CanDelete = False
            EditControls = <>
            RowsHeight = 17
            TitleRowHeight = 17
            OnCheckIfBooleanField = grdAnalyseCheckIfBooleanField
            Columns = <
              item
                Expanded = False
                FieldName = 'NurDateiname'
                PopupMenu = popDatei
                ReadOnly = True
                Title.Caption = 'Datei'
                Width = 300
                Visible = True
              end
              item
                Expanded = False
                FieldName = 'KundeNr'
                PopupMenu = popDatei
                ReadOnly = True
                Title.Caption = 'Kunde-Nr.'
                Width = 55
                Visible = True
              end
              item
                Expanded = False
                FieldName = 'KundeName'
                PopupMenu = popDatei
                ReadOnly = True
                Title.Caption = 'Kunde'
                Width = 175
                Visible = True
              end
              item
                Expanded = False
                FieldName = 'AnzPB'
                PopupMenu = popDatei
                ReadOnly = True
                Title.Caption = '# PB'
                Visible = True
              end
              item
                Expanded = False
                FieldName = 'Ok'
                PopupMenu = popDatei
                Visible = True
              end
              item
                Expanded = False
                FieldName = 'EigeneEmail'
                PopupMenu = popDatei
                Title.Caption = 'Eigene Email'
                Visible = True
              end
              item
                Expanded = False
                FieldName = 'VersandStatus'
                PopupMenu = popDatei
                ReadOnly = True
                Title.Caption = 'VS-Status'
                Width = 100
                Visible = True
              end
              item
                Alignment = taCenter
                Expanded = False
                FieldName = 'Genehmigt'
                ReadOnly = True
                Title.Alignment = taCenter
                Title.Caption = 'G'
                Width = 25
                Visible = True
              end
              item
                Expanded = False
                FieldName = 'NotizVorhanden'
                Title.Alignment = taCenter
                Title.Caption = 'N'
                Width = 25
                Visible = True
              end>
          end
        end
      end
      object pnPB: TJvPanel
        Left = 937
        Top = 0
        Width = 477
        Height = 821
        Align = alRight
        BevelOuter = bvNone
        TabOrder = 1
        Visible = False
        OnResize = FormResize
        object lbStatus: TLabel
          AlignWithMargins = True
          Left = 0
          Top = 103
          Width = 477
          Height = 16
          Margins.Left = 0
          Margins.Top = 0
          Margins.Right = 0
          Align = alTop
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Tahoma'
          Font.Style = [fsBold]
          ParentFont = False
          ExplicitWidth = 4
        end
        object grdAnalyse: TDBCtrlGrid
          Left = 0
          Top = 122
          Width = 477
          Height = 258
          Hint = 'Doppelklick '#246'ffnet Probe'
          Align = alClient
          AllowDelete = False
          AllowInsert = False
          ColCount = 2
          DataSource = srcVersandDtl
          PanelHeight = 129
          PanelWidth = 230
          ParentShowHint = False
          PopupMenu = PopupMenu1
          TabOrder = 0
          RowCount = 2
          ShowHint = True
          OnDblClick = grdAnalyseDblClick
          OnPaintPanel = grdAnalysePaintPanel
          ExplicitLeft = -2
          ExplicitTop = 119
          object Panel1: TPanel
            Left = 0
            Top = 0
            Width = 230
            Height = 129
            Align = alClient
            BevelOuter = bvNone
            TabOrder = 0
            object DBText2: TDBText
              Left = 97
              Top = 29
              Width = 160
              Height = 17
              DataField = 'PBmitVersion'
              DataSource = srcVersandDtl
            end
            object DBText3: TDBText
              Left = 97
              Top = 49
              Width = 160
              Height = 17
              DataField = 'PI'
              DataSource = srcVersandDtl
            end
            object DBText4: TDBText
              Left = 165
              Top = 108
              Width = 105
              Height = 17
              DataField = 'MinTermin'
              DataSource = srcVersandDtl
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clDarkgray
              Font.Height = -11
              Font.Name = 'Tahoma'
              Font.Style = []
              ParentFont = False
            end
            object DBText5: TDBText
              Left = 97
              Top = 89
              Width = 160
              Height = 17
              DataField = 'AnalyseName'
              DataSource = srcVersandDtl
            end
            object Label11: TLabel
              Left = 6
              Top = 29
              Width = 14
              Height = 13
              Caption = 'PB'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -11
              Font.Name = 'Tahoma'
              Font.Style = [fsBold]
              ParentFont = False
            end
            object Label5: TLabel
              Left = 6
              Top = 49
              Width = 12
              Height = 13
              Caption = 'PI'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -11
              Font.Name = 'Tahoma'
              Font.Style = [fsBold]
              ParentFont = False
            end
            object Label6: TLabel
              Left = 6
              Top = 70
              Width = 65
              Height = 13
              Caption = 'Analyse-Nr.'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -11
              Font.Name = 'Tahoma'
              Font.Style = [fsBold]
              ParentFont = False
            end
            object Label7: TLabel
              Left = 6
              Top = 89
              Width = 82
              Height = 13
              Caption = 'Analyse-Name'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -11
              Font.Name = 'Tahoma'
              Font.Style = [fsBold]
              ParentFont = False
            end
            object Label14: TLabel
              Left = 6
              Top = 108
              Width = 40
              Height = 13
              Caption = 'Termin'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -11
              Font.Name = 'Tahoma'
              Font.Style = [fsBold]
              ParentFont = False
            end
            object DBText1: TDBText
              Left = 97
              Top = 69
              Width = 67
              Height = 17
              DataField = 'AnalyseNr'
              DataSource = srcVersandDtl
            end
            object DBText8: TDBText
              Left = 97
              Top = 108
              Width = 63
              Height = 17
              DataField = 'Termin'
              DataSource = srcVersandDtl
            end
            object imgGenehmigt: TJvDBImage
              Left = 3
              Top = 4
              Width = 25
              Height = 23
              BorderStyle = bsNone
              DataField = 'GenehmigtImg'
              DataSource = srcVersandDtl
              ParentColor = True
              ParentShowHint = False
              QuickDraw = False
              ShowHint = False
              TabOrder = 0
              OnMouseMove = imgGenehmigtMouseMove
              BevelInner = bvNone
              BevelOuter = bvNone
              Transparent = True
              OnGetGraphicClass = imgGenehmigtGetGraphicClass
            end
          end
        end
        object JvGroupBox2: TJvGroupBox
          AlignWithMargins = True
          Left = 0
          Top = 10
          Width = 477
          Height = 88
          Margins.Left = 0
          Margins.Top = 10
          Margins.Right = 0
          Margins.Bottom = 5
          Align = alTop
          Caption = 'In Analyse-Ergebnissen suchen'
          TabOrder = 1
          object Label3: TLabel
            Left = 12
            Top = 34
            Width = 66
            Height = 16
            Caption = 'PB suchen'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -13
            Font.Name = 'Tahoma'
            Font.Style = [fsBold]
            ParentFont = False
          end
          object PI: TLabel
            Left = 12
            Top = 59
            Width = 63
            Height = 16
            Caption = 'PI suchen'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -13
            Font.Name = 'Tahoma'
            Font.Style = [fsBold]
            ParentFont = False
          end
          object cmbPI: TJvComboBox
            Left = 81
            Top = 55
            Width = 145
            Height = 21
            AutoComplete = False
            AutoDropDown = True
            DropDownCount = 32
            Sorted = True
            TabOrder = 0
            Text = ''
            OnChange = edPIxExit
            OnEnter = edPIxExit
          end
          object cmbPB: TJvComboBox
            Left = 81
            Top = 33
            Width = 145
            Height = 21
            AutoComplete = False
            AutoDropDown = True
            DropDownCount = 32
            Sorted = True
            TabOrder = 1
            Text = ''
            OnChange = edPBExit
            OnEnter = edPBExit
          end
        end
        object JvPanel3: TJvPanel
          Left = 0
          Top = 480
          Width = 477
          Height = 341
          Align = alBottom
          BevelOuter = bvNone
          TabOrder = 2
          object DBText7: TDBText
            AlignWithMargins = True
            Left = 3
            Top = 3
            Width = 471
            Height = 13
            Align = alTop
            AutoSize = True
            DataField = 'BemerkungTitel'
            DataSource = srcVersandDtl
            ExplicitWidth = 41
          end
          object DBMemo1: TDBMemo
            AlignWithMargins = True
            Left = 3
            Top = 22
            Width = 471
            Height = 83
            Align = alTop
            BorderStyle = bsNone
            DataField = 'Bemerkung'
            DataSource = srcVersandDtl
            ReadOnly = True
            TabOrder = 0
          end
          object JvPanel4: TJvPanel
            Left = 0
            Top = 108
            Width = 477
            Height = 118
            Align = alClient
            BevelOuter = bvNone
            TabOrder = 1
            object DBText6: TDBText
              AlignWithMargins = True
              Left = 3
              Top = 3
              Width = 471
              Height = 13
              Align = alTop
              AutoSize = True
              DataField = 'BemerkungPbWesenTitel'
              DataSource = srcVersandDtl
              ExplicitWidth = 41
            end
            object DBMemo2: TDBMemo
              AlignWithMargins = True
              Left = 3
              Top = 22
              Width = 471
              Height = 93
              Align = alClient
              BorderStyle = bsNone
              DataField = 'BemerkungPbWesen'
              DataSource = srcVersandDtl
              ReadOnly = True
              TabOrder = 0
            end
          end
          object JvPanel6: TJvPanel
            Left = 0
            Top = 226
            Width = 477
            Height = 115
            Align = alBottom
            BevelOuter = bvNone
            TabOrder = 2
            object Label12: TLabel
              Left = 0
              Top = 0
              Width = 477
              Height = 13
              Align = alTop
              Caption = 'Notizen aus Portal'
              ExplicitWidth = 87
            end
            object DBMemo3: TDBMemo
              Left = 0
              Top = 13
              Width = 477
              Height = 102
              Align = alClient
              BorderStyle = bsNone
              DataField = 'AlleNotizen'
              DataSource = srcVersandMst
              ReadOnly = True
              ScrollBars = ssBoth
              TabOrder = 0
            end
          end
        end
        object JvPanel7: TJvPanel
          Left = 0
          Top = 380
          Width = 477
          Height = 100
          Align = alBottom
          BevelOuter = bvNone
          TabOrder = 3
          object Label13: TLabel
            AlignWithMargins = True
            Left = 3
            Top = 3
            Width = 471
            Height = 13
            Align = alTop
            Caption = 'Vereinbarungen'
            ExplicitWidth = 76
          end
          object DBMemo4: TDBMemo
            AlignWithMargins = True
            Left = 3
            Top = 22
            Width = 471
            Height = 97
            Align = alTop
            BorderStyle = bsNone
            DataField = 'Vereinbarungen'
            DataSource = srcVersandMst
            ReadOnly = True
            TabOrder = 0
          end
        end
      end
    end
  end
  object srcVersandDtl: TJvDataSource
    OnDataSetScrolled = srcVersandDtlDataSetScrolled
    Left = 368
    Top = 288
  end
  object popDatei: TJvPopupMenu
    ImageMargin.Left = 0
    ImageMargin.Top = 0
    ImageMargin.Right = 0
    ImageMargin.Bottom = 0
    ImageSize.Height = 0
    ImageSize.Width = 0
    Left = 448
    Top = 304
    object PBansehen1: TMenuItem
      Caption = #214'ffne PB-PDF'
      OnClick = PBansehen1Click
    end
    object mnPI_Loeschen: TMenuItem
      Caption = 'PI l'#246'schen'
      OnClick = mnPI_LoeschenClick
    end
  end
  object srcVersandMst: TJvDataSource
    OnDataChange = srcVersandMstDataChange
    OnUpdateData = srcVersandMstUpdateData
    Left = 568
    Top = 288
  end
  object selOutOrdner: TJvSelectDirectory
    Left = 1200
    Top = 104
  end
  object selArchivOrdner: TJvSelectDirectory
    Left = 1168
    Top = 96
  end
  object OpenTemplateDialog: TFileOpenDialog
    FavoriteLinks = <>
    FileTypes = <
      item
        DisplayName = 'HTML'
        FileMask = '*.html'
      end>
    Options = [fdoPathMustExist, fdoCreatePrompt]
    Left = 1280
    Top = 104
  end
  object PopupMenu1: TPopupMenu
    Left = 1160
    Top = 360
    object PIffnen1: TMenuItem
      Caption = 'PI '#246'ffnen'
      OnClick = grdAnalyseDblClick
    end
  end
end
