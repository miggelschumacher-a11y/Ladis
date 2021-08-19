object fAuftragOhnePi: TfAuftragOhnePi
  Left = 0
  Top = 0
  Caption = 'CSM'
  ClientHeight = 648
  ClientWidth = 1052
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  OnClose = FormClose
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  PixelsPerInch = 96
  TextHeight = 13
  object Panel1: TPanel
    AlignWithMargins = True
    Left = 10
    Top = 10
    Width = 1032
    Height = 628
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
      Width = 1032
      Height = 628
      ActivePage = TabSheet1
      Align = alClient
      TabOrder = 0
      object TabSheet1: TTabSheet
        Caption = 'Importierte Daten'
        object Splitter1: TSplitter
          Left = 0
          Top = 271
          Width = 1024
          Height = 5
          Cursor = crVSplit
          Align = alBottom
          ExplicitTop = 501
          ExplicitWidth = 1032
        end
        object Panel4: TPanel
          Left = 0
          Top = 0
          Width = 1024
          Height = 33
          Align = alTop
          BevelOuter = bvNone
          TabOrder = 0
          object Label1: TLabel
            Left = 8
            Top = 12
            Width = 52
            Height = 13
            Caption = 'Von Datum'
          end
          object Label2: TLabel
            Left = 180
            Top = 11
            Width = 47
            Height = 13
            Caption = 'Bis Datum'
          end
          object Status: TLabel
            Left = 338
            Top = 11
            Width = 31
            Height = 13
            Caption = 'Status'
            Visible = False
          end
          object Label5: TLabel
            Left = 520
            Top = 10
            Width = 94
            Height = 13
            Caption = 'Sample-Code filtern'
          end
          object edVonDatum: TDateTimePicker
            Left = 66
            Top = 6
            Width = 94
            Height = 21
            Date = 43096.452753553240000000
            Time = 43096.452753553240000000
            ShowCheckbox = True
            TabOrder = 0
          end
          object edBisDatum: TDateTimePicker
            Left = 233
            Top = 6
            Width = 94
            Height = 21
            Date = 43096.452888159720000000
            Time = 43096.452888159720000000
            ShowCheckbox = True
            Checked = False
            TabOrder = 1
          end
          object Button1: TButton
            Left = 333
            Top = 3
            Width = 75
            Height = 25
            Caption = 'Lade Daten'
            TabOrder = 2
            OnClick = Button1Click
          end
          object btnImport: TButton
            Left = 414
            Top = 3
            Width = 75
            Height = 25
            Caption = 'Importieren '
            TabOrder = 3
            OnClick = btnImportClick
          end
          object edSuche: TEdit
            Left = 626
            Top = 6
            Width = 135
            Height = 21
            TabOrder = 4
            OnChange = edSucheChange
          end
        end
        object Panel3: TPanel
          Left = 0
          Top = 33
          Width = 1024
          Height = 238
          Align = alClient
          BevelOuter = bvNone
          TabOrder = 1
          object grdMaster: TDBGrid
            Left = 0
            Top = 0
            Width = 1024
            Height = 213
            Margins.Left = 0
            Margins.Top = 0
            Margins.Right = 0
            Margins.Bottom = 5
            Align = alClient
            DataSource = srcMaster
            Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgConfirmDelete, dgCancelOnExit, dgMultiSelect, dgTitleClick, dgTitleHotTrack]
            PopupMenu = PopupMenu1
            TabOrder = 0
            TitleFont.Charset = DEFAULT_CHARSET
            TitleFont.Color = clWindowText
            TitleFont.Height = -11
            TitleFont.Name = 'Tahoma'
            TitleFont.Style = []
            OnCellClick = grdMasterCellClick
            OnDrawDataCell = grdMasterDrawDataCell
            OnDblClick = grdMasterDblClick
            OnKeyUp = grdMasterKeyUp
          end
          object DBNavigator3: TDBNavigator
            Left = 0
            Top = 213
            Width = 1024
            Height = 25
            DataSource = srcMaster
            VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast, nbDelete]
            Align = alBottom
            Kind = dbnHorizontal
            TabOrder = 1
          end
        end
        object Panel2: TPanel
          Left = 0
          Top = 276
          Width = 1024
          Height = 324
          Align = alBottom
          BevelOuter = bvNone
          TabOrder = 2
          object grdDetail: TDBGrid
            Left = 0
            Top = 0
            Width = 1024
            Height = 324
            Align = alClient
            DataSource = srcDetail
            Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgAlwaysShowSelection, dgConfirmDelete, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
            TabOrder = 0
            TitleFont.Charset = DEFAULT_CHARSET
            TitleFont.Color = clWindowText
            TitleFont.Height = -11
            TitleFont.Name = 'Tahoma'
            TitleFont.Style = []
          end
        end
      end
      object TabSheet2: TTabSheet
        Caption = 'Versand'
        ImageIndex = 1
        object PageControl2: TPageControl
          Left = 0
          Top = 0
          Width = 1024
          Height = 600
          ActivePage = TabSheet4
          Align = alClient
          TabOrder = 0
          object TabSheet3: TTabSheet
            Caption = 'Versenden und Historie'
            object Splitter2: TSplitter
              Left = 0
              Top = 176
              Width = 1016
              Height = 5
              Cursor = crVSplit
              Align = alTop
              Beveled = True
              ExplicitLeft = -48
              ExplicitTop = 238
            end
            object Panel6: TPanel
              Left = 0
              Top = 181
              Width = 1016
              Height = 391
              Align = alClient
              BevelOuter = bvNone
              TabOrder = 0
              object lbInhaltVersandDatei: TLabel
                AlignWithMargins = True
                Left = 3
                Top = 3
                Width = 1010
                Height = 23
                Align = alTop
                Caption = 'Inhalt der Versanddatei'
                Font.Charset = DEFAULT_CHARSET
                Font.Color = clWindowText
                Font.Height = -19
                Font.Name = 'Tahoma'
                Font.Style = []
                ParentFont = False
                ExplicitWidth = 198
              end
              object grdCSV: TStringGrid
                Left = 0
                Top = 29
                Width = 1016
                Height = 362
                Align = alClient
                BevelInner = bvNone
                BevelOuter = bvNone
                BorderStyle = bsNone
                Color = clBtnFace
                FixedCols = 0
                Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRangeSelect, goColSizing, goColMoving, goRowSelect]
                TabOrder = 0
              end
            end
            object Panel7: TPanel
              Left = 0
              Top = 0
              Width = 1016
              Height = 176
              Align = alTop
              BevelOuter = bvNone
              TabOrder = 1
              object DBGrid1: TDBGrid
                Left = 0
                Top = 39
                Width = 737
                Height = 137
                Align = alClient
                BorderStyle = bsNone
                DataSource = srcHistMaster
                Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
                TabOrder = 0
                TitleFont.Charset = DEFAULT_CHARSET
                TitleFont.Color = clWindowText
                TitleFont.Height = -11
                TitleFont.Name = 'Tahoma'
                TitleFont.Style = []
              end
              object Panel9: TPanel
                Left = 737
                Top = 39
                Width = 279
                Height = 137
                Align = alRight
                BevelOuter = bvNone
                Caption = 'Panel9'
                TabOrder = 1
                object lbEmpfaengerEmail: TLabel
                  AlignWithMargins = True
                  Left = 3
                  Top = 3
                  Width = 273
                  Height = 13
                  Align = alTop
                  Caption = 'Email-Empf'#228'nger'
                  ExplicitWidth = 80
                end
                object DBMemo1: TDBMemo
                  AlignWithMargins = True
                  Left = 3
                  Top = 22
                  Width = 273
                  Height = 112
                  Align = alClient
                  DataField = 'EmpfaengerEmail'
                  DataSource = srcHistMaster
                  TabOrder = 0
                end
              end
              object Panel5: TPanel
                Left = 0
                Top = 0
                Width = 1016
                Height = 39
                Align = alTop
                BevelOuter = bvNone
                TabOrder = 2
                object Label3: TLabel
                  Left = 8
                  Top = 12
                  Width = 52
                  Height = 13
                  Caption = 'Von Datum'
                end
                object Label4: TLabel
                  Left = 180
                  Top = 11
                  Width = 47
                  Height = 13
                  Caption = 'Bis Datum'
                end
                object edBisVersandDatum: TDateTimePicker
                  Left = 233
                  Top = 6
                  Width = 94
                  Height = 21
                  Date = 43096.452888159720000000
                  Time = 43096.452888159720000000
                  ShowCheckbox = True
                  Checked = False
                  TabOrder = 0
                end
                object btnLadeVersandHist: TButton
                  Left = 333
                  Top = 2
                  Width = 76
                  Height = 25
                  Caption = 'Lade Daten'
                  TabOrder = 1
                  OnClick = btnLadeVersandHistClick
                end
                object btnVersand: TButton
                  Left = 436
                  Top = 2
                  Width = 128
                  Height = 25
                  Caption = 'Ergebniss versenden'
                  TabOrder = 2
                  OnClick = btnVersandClick
                end
              end
            end
            object edVonVersandDatum: TDateTimePicker
              Left = 66
              Top = 6
              Width = 94
              Height = 21
              Date = 43096.452753553240000000
              Time = 43096.452753553240000000
              ShowCheckbox = True
              TabOrder = 2
            end
          end
          object TabSheet4: TTabSheet
            Caption = 'Email-Adressen'
            ImageIndex = 1
            object Panel8: TPanel
              AlignWithMargins = True
              Left = 3
              Top = 3
              Width = 1010
              Height = 566
              Align = alClient
              BevelOuter = bvNone
              TabOrder = 0
              object grdEmail: TDBGrid
                Left = 0
                Top = 0
                Width = 1010
                Height = 541
                Align = alClient
                DataSource = srcEmail
                TabOrder = 0
                TitleFont.Charset = DEFAULT_CHARSET
                TitleFont.Color = clWindowText
                TitleFont.Height = -11
                TitleFont.Name = 'Tahoma'
                TitleFont.Style = []
              end
              object DBNavigator2: TDBNavigator
                Left = 0
                Top = 541
                Width = 1010
                Height = 25
                DataSource = srcEmail
                Align = alBottom
                Kind = dbnHorizontal
                TabOrder = 1
              end
            end
          end
        end
      end
      object TabSheet5: TTabSheet
        Caption = 'Parameter'
        ImageIndex = 2
        object Panel10: TPanel
          AlignWithMargins = True
          Left = 3
          Top = 3
          Width = 1018
          Height = 594
          Align = alClient
          BevelOuter = bvNone
          TabOrder = 0
          object grdParameter: TDBGrid
            Left = 0
            Top = 0
            Width = 1018
            Height = 569
            Align = alClient
            DataSource = srcParameter
            TabOrder = 0
            TitleFont.Charset = DEFAULT_CHARSET
            TitleFont.Color = clWindowText
            TitleFont.Height = -11
            TitleFont.Name = 'Tahoma'
            TitleFont.Style = []
          end
          object DBNavigator1: TDBNavigator
            Left = 0
            Top = 569
            Width = 1018
            Height = 25
            DataSource = srcParameter
            Align = alBottom
            Kind = dbnHorizontal
            TabOrder = 1
          end
        end
      end
      object TabSheet6: TTabSheet
        Caption = 'Einstellungen'
        ImageIndex = 3
        object Panel11: TPanel
          AlignWithMargins = True
          Left = 3
          Top = 3
          Width = 1018
          Height = 594
          Align = alClient
          BevelOuter = bvNone
          TabOrder = 0
          object Label6: TLabel
            Left = 0
            Top = 4
            Width = 69
            Height = 13
            Caption = 'Tage bis fertig'
          end
          object edFertigTage: TMaskEdit
            Left = 75
            Top = 1
            Width = 29
            Height = 21
            Alignment = taRightJustify
            EditMask = '999;1; '
            MaxLength = 3
            TabOrder = 0
            Text = '   '
            OnExit = edFertigTageExit
          end
        end
      end
    end
  end
  object srcMaster: TDataSource
    DataSet = dUniLabSql.qrMaster
    Left = 736
    Top = 344
  end
  object srcDetail: TDataSource
    DataSet = dUniLabSql.qrDetail
    Left = 736
    Top = 400
  end
  object srcHistMaster: TDataSource
    OnDataChange = srcHistMasterDataChange
    Left = 824
    Top = 344
  end
  object PopupMenu1: TPopupMenu
    Left = 240
    Top = 64
    object AlleohnePIauswhlen1: TMenuItem
      Caption = 'Alle ohne PI ausw'#228'hlen'
      OnClick = AlleohnePIauswhlen1Click
    end
    object PIsfrAuswahlanlegen1: TMenuItem
      Caption = 'Auswahl -> PIs '
      OnClick = PIsfrAuswahlanlegen1Click
    end
  end
  object srcEmail: TDataSource
    Left = 824
    Top = 400
  end
  object srcParameter: TDataSource
    OnDataChange = srcParameterDataChange
    Left = 736
    Top = 456
  end
  object srcKonfig: TDataSource
    OnStateChange = srcKonfigStateChange
    Left = 824
    Top = 456
  end
end
