object Auftragposten: TAuftragposten
  Left = 0
  Top = 0
  Caption = 'Auftragposten'
  ClientHeight = 688
  ClientWidth = 1091
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poDesktopCenter
  OnClose = FormClose
  OnCreate = FormCreate
  PixelsPerInch = 96
  TextHeight = 13
  object Panel1: TPanel
    AlignWithMargins = True
    Left = 10
    Top = 10
    Width = 1071
    Height = 668
    Margins.Left = 10
    Margins.Top = 10
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object PageControl1: TPageControl
      Left = 0
      Top = 0
      Width = 1071
      Height = 668
      ActivePage = TabSheet1
      Align = alClient
      TabOrder = 0
      object TabSheet1: TTabSheet
        Caption = 'AuftragPostenType'
        object Panel2: TPanel
          Left = 0
          Top = 0
          Width = 1063
          Height = 88
          Align = alTop
          BevelOuter = bvNone
          TabOrder = 0
          object Label1: TLabel
            Left = 24
            Top = 10
            Width = 18
            Height = 13
            Caption = 'Von'
          end
          object Label2: TLabel
            Left = 151
            Top = 8
            Width = 13
            Height = 13
            Caption = 'Bis'
          end
          object dtpVon: TDateTimePicker
            Left = 48
            Top = 4
            Width = 97
            Height = 21
            Date = 43544.350664849540000000
            Time = 43544.350664849540000000
            TabOrder = 0
          end
          object dtpBis: TDateTimePicker
            Left = 170
            Top = 4
            Width = 97
            Height = 21
            Date = 43544.350664849540000000
            Time = 43544.350664849540000000
            TabOrder = 1
          end
          object GroupBox1: TGroupBox
            Left = 373
            Top = 5
            Width = 216
            Height = 73
            Caption = 'Filter'
            TabOrder = 2
            object Label3: TLabel
              Left = 21
              Top = 47
              Width = 43
              Height = 13
              Caption = 'Rech-Nr.'
            end
            object Label4: TLabel
              Left = 21
              Top = 22
              Width = 55
              Height = 13
              Caption = 'Kunden-Nr.'
            end
            object edKundenFilter: TEdit
              Left = 80
              Top = 18
              Width = 121
              Height = 21
              TabOrder = 0
              OnChange = edKundenFilterChange
            end
            object edRgNrFilter: TEdit
              Left = 80
              Top = 41
              Width = 121
              Height = 21
              TabOrder = 1
              OnChange = edRgNrFilterChange
            end
          end
          object Button1: TButton
            Left = 273
            Top = 3
            Width = 75
            Height = 25
            Caption = 'Laden'
            TabOrder = 3
            OnClick = Button1Click
          end
        end
        object Panel4: TPanel
          Left = 0
          Top = 88
          Width = 1063
          Height = 552
          Margins.Left = 10
          Margins.Top = 0
          Margins.Right = 10
          Margins.Bottom = 10
          Align = alClient
          BevelOuter = bvNone
          TabOrder = 1
          object Splitter1: TSplitter
            Left = 668
            Top = 0
            Height = 552
            Align = alRight
            ExplicitLeft = 256
            ExplicitTop = 216
            ExplicitHeight = 100
          end
          object Panel3: TPanel
            Left = 0
            Top = 0
            Width = 668
            Height = 552
            Align = alClient
            BevelOuter = bvNone
            TabOrder = 0
            object DBGrid1: TDBGrid
              Left = 0
              Top = 25
              Width = 668
              Height = 527
              Align = alClient
              DataSource = srcPos
              TabOrder = 0
              TitleFont.Charset = DEFAULT_CHARSET
              TitleFont.Color = clWindowText
              TitleFont.Height = -11
              TitleFont.Name = 'Tahoma'
              TitleFont.Style = []
            end
            object Panel6: TPanel
              Left = 0
              Top = 0
              Width = 668
              Height = 25
              Align = alTop
              BevelOuter = bvNone
              TabOrder = 1
              object Label5: TLabel
                Left = 21
                Top = 6
                Width = 140
                Height = 13
                Caption = 'Struktur: AuftragPostenType'
              end
            end
          end
          object Panel5: TPanel
            Left = 671
            Top = 0
            Width = 392
            Height = 552
            Align = alRight
            BevelOuter = bvNone
            TabOrder = 1
            object Panel7: TPanel
              Left = 0
              Top = 0
              Width = 392
              Height = 25
              Align = alTop
              BevelOuter = bvNone
              TabOrder = 0
              object Label6: TLabel
                Left = 21
                Top = 6
                Width = 158
                Height = 13
                Caption = 'Struktur: AuftragPostenOrgType'
              end
            end
            object DBGrid2: TDBGrid
              Left = 0
              Top = 25
              Width = 392
              Height = 527
              Align = alClient
              DataSource = srcPosEx
              TabOrder = 1
              TitleFont.Charset = DEFAULT_CHARSET
              TitleFont.Color = clWindowText
              TitleFont.Height = -11
              TitleFont.Name = 'Tahoma'
              TitleFont.Style = []
            end
          end
        end
      end
      object TabSheet2: TTabSheet
        Caption = 'ProbenType und PruefTyp'
        ImageIndex = 1
        object Panel9: TPanel
          Left = 0
          Top = 34
          Width = 1063
          Height = 606
          Align = alClient
          BevelOuter = bvNone
          TabOrder = 0
          object Splitter2: TSplitter
            Left = 769
            Top = 0
            Width = 5
            Height = 606
            ExplicitLeft = 664
            ExplicitTop = -24
            ExplicitHeight = 491
          end
          object Panel12: TPanel
            Left = 774
            Top = 0
            Width = 289
            Height = 606
            Align = alClient
            BevelOuter = bvNone
            TabOrder = 0
            object Label8: TLabel
              Left = 0
              Top = 0
              Width = 289
              Height = 13
              Align = alTop
              Alignment = taCenter
              Caption = 'PruefTyp'
              ExplicitWidth = 44
            end
            object Splitter6: TSplitter
              Left = 0
              Top = 185
              Width = 289
              Height = 5
              Cursor = crVSplit
              Align = alTop
              ExplicitLeft = 1
              ExplicitTop = 14
              ExplicitWidth = 287
            end
            object Splitter7: TSplitter
              Left = 0
              Top = 454
              Width = 289
              Height = 5
              Cursor = crVSplit
              Align = alBottom
              ExplicitLeft = 1
              ExplicitTop = 14
              ExplicitWidth = 287
            end
            object Panel13: TPanel
              Left = 0
              Top = 190
              Width = 289
              Height = 264
              Align = alClient
              TabOrder = 0
              object Label11: TLabel
                Left = 1
                Top = 1
                Width = 287
                Height = 13
                Align = alTop
                Alignment = taCenter
                Caption = 'Messwerte'
                ExplicitWidth = 52
              end
              object DBGrid4: TDBGrid
                Left = 1
                Top = 14
                Width = 287
                Height = 249
                Align = alClient
                DataSource = srcMesswert
                Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgConfirmDelete, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
                TabOrder = 0
                TitleFont.Charset = DEFAULT_CHARSET
                TitleFont.Color = clWindowText
                TitleFont.Height = -11
                TitleFont.Name = 'Tahoma'
                TitleFont.Style = []
              end
            end
            object Panel14: TPanel
              Left = 0
              Top = 13
              Width = 289
              Height = 172
              Align = alTop
              TabOrder = 1
              object DBGrid3: TDBGrid
                Left = 1
                Top = 1
                Width = 287
                Height = 170
                Align = alClient
                BorderStyle = bsNone
                DataSource = srcPruefTyp
                Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgConfirmDelete, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
                TabOrder = 0
                TitleFont.Charset = DEFAULT_CHARSET
                TitleFont.Color = clWindowText
                TitleFont.Height = -11
                TitleFont.Name = 'Tahoma'
                TitleFont.Style = []
              end
            end
            object Panel15: TPanel
              Left = 0
              Top = 459
              Width = 289
              Height = 147
              Align = alBottom
              TabOrder = 2
              object Label12: TLabel
                Left = 1
                Top = 1
                Width = 287
                Height = 13
                Align = alTop
                Alignment = taCenter
                Caption = 'BestGrenzen'
                ExplicitWidth = 61
              end
              object DBGrid5: TDBGrid
                Left = 1
                Top = 14
                Width = 287
                Height = 132
                Align = alClient
                DataSource = srcBestGrenzen
                Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgConfirmDelete, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
                TabOrder = 0
                TitleFont.Charset = DEFAULT_CHARSET
                TitleFont.Color = clWindowText
                TitleFont.Height = -11
                TitleFont.Name = 'Tahoma'
                TitleFont.Style = []
              end
            end
          end
          object Panel11: TPanel
            Left = 0
            Top = 0
            Width = 769
            Height = 606
            Align = alLeft
            BevelOuter = bvNone
            TabOrder = 1
            object Label7: TLabel
              Left = 0
              Top = 0
              Width = 769
              Height = 13
              Align = alTop
              Alignment = taCenter
              Caption = 'ProbenTyp'
              ExplicitWidth = 52
            end
            object Splitter3: TSplitter
              Left = 0
              Top = 497
              Width = 769
              Height = 5
              Cursor = crVSplit
              Align = alBottom
              ExplicitTop = 508
            end
            object Splitter4: TSplitter
              Left = 0
              Top = 382
              Width = 769
              Height = 5
              Cursor = crVSplit
              Align = alBottom
              ExplicitLeft = 8
              ExplicitTop = 492
            end
            object Splitter5: TSplitter
              Left = 0
              Top = 273
              Width = 769
              Height = 5
              Cursor = crVSplit
              Align = alTop
              ExplicitLeft = -6
              ExplicitTop = 284
            end
            object Panel16: TPanel
              Left = 0
              Top = 278
              Width = 769
              Height = 104
              Align = alClient
              TabOrder = 0
              object Label14: TLabel
                Left = 1
                Top = 1
                Width = 767
                Height = 13
                Align = alTop
                Alignment = taCenter
                Caption = 'ProbePruefauftrag'
                ExplicitWidth = 90
              end
              object DBGrid6: TDBGrid
                Left = 1
                Top = 14
                Width = 767
                Height = 89
                Align = alClient
                DataSource = srcProbePruefauftrag
                Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgConfirmDelete, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
                TabOrder = 0
                TitleFont.Charset = DEFAULT_CHARSET
                TitleFont.Color = clWindowText
                TitleFont.Height = -11
                TitleFont.Name = 'Tahoma'
                TitleFont.Style = []
              end
            end
            object Panel17: TPanel
              Left = 0
              Top = 13
              Width = 769
              Height = 260
              Align = alTop
              TabOrder = 1
              object PageControl2: TPageControl
                Left = 1
                Top = 1
                Width = 767
                Height = 233
                ActivePage = TabSheet3
                Align = alClient
                TabOrder = 0
                object TabSheet3: TTabSheet
                  Caption = 'Normale Felder'
                  object DBGrid7: TDBGrid
                    Left = 0
                    Top = 0
                    Width = 759
                    Height = 205
                    Align = alClient
                    BorderStyle = bsNone
                    DataSource = srcProbenTyp
                    Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgConfirmDelete, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
                    TabOrder = 0
                    TitleFont.Charset = DEFAULT_CHARSET
                    TitleFont.Color = clWindowText
                    TitleFont.Height = -11
                    TitleFont.Name = 'Tahoma'
                    TitleFont.Style = []
                  end
                end
                object TabSheet4: TTabSheet
                  Caption = 'Langtexte'
                  ImageIndex = 1
                  object Panel8: TPanel
                    Left = 555
                    Top = 0
                    Width = 204
                    Height = 205
                    Align = alClient
                    BevelOuter = bvNone
                    TabOrder = 0
                    object Label16: TLabel
                      Left = 0
                      Top = 0
                      Width = 204
                      Height = 13
                      Align = alTop
                      Alignment = taCenter
                      Caption = 'SPB_Beurteilung'
                      ExplicitWidth = 78
                    end
                    object DBMemo1: TDBMemo
                      Left = 0
                      Top = 13
                      Width = 204
                      Height = 192
                      Align = alClient
                      DataField = 'SPB_Beurteilung'
                      DataSource = srcProbenTyp
                      TabOrder = 0
                    end
                  end
                  object Panel20: TPanel
                    Left = 370
                    Top = 0
                    Width = 185
                    Height = 205
                    Align = alLeft
                    BevelOuter = bvNone
                    TabOrder = 1
                    object Label17: TLabel
                      Left = 0
                      Top = 0
                      Width = 185
                      Height = 13
                      Align = alTop
                      Alignment = taCenter
                      Caption = 'Historie'
                      ExplicitWidth = 36
                    end
                    object DBMemo2: TDBMemo
                      Left = 0
                      Top = 13
                      Width = 185
                      Height = 192
                      Align = alClient
                      DataField = 'Historie'
                      DataSource = srcProbenTyp
                      TabOrder = 0
                    end
                  end
                  object Panel21: TPanel
                    Left = 185
                    Top = 0
                    Width = 185
                    Height = 205
                    Align = alLeft
                    BevelOuter = bvNone
                    TabOrder = 2
                    object Label18: TLabel
                      Left = 0
                      Top = 0
                      Width = 185
                      Height = 13
                      Align = alTop
                      Alignment = taCenter
                      Caption = 'PaBemerkung'
                      ExplicitWidth = 65
                    end
                    object DBMemo3: TDBMemo
                      Left = 0
                      Top = 13
                      Width = 185
                      Height = 192
                      Align = alClient
                      DataField = 'PaBemerkung'
                      DataSource = srcProbenTyp
                      TabOrder = 0
                    end
                  end
                  object Panel22: TPanel
                    Left = 0
                    Top = 0
                    Width = 185
                    Height = 205
                    Align = alLeft
                    BevelOuter = bvNone
                    TabOrder = 3
                    object Label19: TLabel
                      Left = 0
                      Top = 0
                      Width = 185
                      Height = 13
                      Align = alTop
                      Alignment = taCenter
                      Caption = 'Infos'
                      ExplicitWidth = 25
                    end
                    object DBMemo4: TDBMemo
                      Left = 0
                      Top = 13
                      Width = 185
                      Height = 192
                      Align = alClient
                      DataField = 'Infos'
                      DataSource = srcProbenTyp
                      TabOrder = 0
                    end
                  end
                end
              end
              object DBNavigator1: TDBNavigator
                Left = 1
                Top = 234
                Width = 767
                Height = 25
                DataSource = srcProbenTyp
                VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast, nbDelete, nbRefresh]
                Align = alBottom
                Kind = dbnHorizontal
                TabOrder = 1
                BeforeAction = DBNavigator1BeforeAction
              end
            end
            object Panel18: TPanel
              Left = 0
              Top = 502
              Width = 769
              Height = 104
              Align = alBottom
              TabOrder = 2
              object Label15: TLabel
                Left = 1
                Top = 1
                Width = 767
                Height = 13
                Align = alTop
                Alignment = taCenter
                Caption = 'Nachuntersuchnungen'
                ExplicitWidth = 108
              end
              object DBGrid8: TDBGrid
                Left = 1
                Top = 14
                Width = 767
                Height = 89
                Align = alClient
                DataSource = srcNU
                Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgConfirmDelete, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
                TabOrder = 0
                TitleFont.Charset = DEFAULT_CHARSET
                TitleFont.Color = clWindowText
                TitleFont.Height = -11
                TitleFont.Name = 'Tahoma'
                TitleFont.Style = []
              end
            end
            object Panel19: TPanel
              Left = 0
              Top = 387
              Width = 769
              Height = 110
              Align = alBottom
              TabOrder = 3
              object Label13: TLabel
                Left = 1
                Top = 1
                Width = 767
                Height = 13
                Align = alTop
                Alignment = taCenter
                Caption = 'Wenn-Dann'
                ExplicitWidth = 57
              end
              object DBGrid9: TDBGrid
                Left = 1
                Top = 14
                Width = 767
                Height = 95
                Align = alClient
                DataSource = srcWD
                Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgConfirmDelete, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
                TabOrder = 0
                TitleFont.Charset = DEFAULT_CHARSET
                TitleFont.Color = clWindowText
                TitleFont.Height = -11
                TitleFont.Name = 'Tahoma'
                TitleFont.Style = []
              end
            end
          end
        end
        object Panel10: TPanel
          Left = 0
          Top = 0
          Width = 1063
          Height = 34
          Align = alTop
          BevelOuter = bvNone
          TabOrder = 1
          object Label9: TLabel
            Left = 8
            Top = 8
            Width = 10
            Height = 13
            Caption = 'PI'
          end
          object edPI: TEdit
            Left = 45
            Top = 5
            Width = 110
            Height = 21
            TabOrder = 0
            OnKeyDown = edPIKeyDown
          end
          object btnLadeProbenTyp: TButton
            Left = 164
            Top = 3
            Width = 75
            Height = 25
            Caption = 'Laden'
            TabOrder = 1
            OnClick = btnLadeProbenTypClick
          end
          object btnClear: TButton
            Left = 245
            Top = 3
            Width = 75
            Height = 25
            Caption = 'Clear'
            TabOrder = 2
            OnClick = btnClearClick
          end
        end
      end
    end
  end
  object srcPos: TDataSource
    Left = 64
    Top = 80
  end
  object srcPosEx: TDataSource
    Left = 176
    Top = 80
  end
  object srcProbenTyp: TDataSource
    Left = 64
    Top = 136
  end
  object srcProbePruefauftrag: TDataSource
    Left = 176
    Top = 136
  end
  object srcPruefTyp: TDataSource
    Left = 312
    Top = 136
  end
  object srcNU: TDataSource
    Left = 64
    Top = 200
  end
  object srcWD: TDataSource
    Left = 176
    Top = 200
  end
  object srcBestGrenzen: TDataSource
    Left = 392
    Top = 200
  end
  object srcMesswert: TDataSource
    Left = 312
    Top = 200
  end
end
