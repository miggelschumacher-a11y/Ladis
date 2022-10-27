object ProbenBrow: TProbenBrow
  Left = 0
  Top = 0
  Caption = 'Proben'
  ClientHeight = 1000
  ClientWidth = 969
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
    Width = 949
    Height = 990
    Margins.Left = 10
    Margins.Top = 0
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object JvSplitter1: TJvSplitter
      Left = 0
      Top = 315
      Width = 949
      Height = 5
      Cursor = crVSplit
      Align = alBottom
      ExplicitTop = 237
    end
    object JvPanel2: TJvPanel
      Left = 0
      Top = 0
      Width = 949
      Height = 121
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 0
    end
    object grdProbe: TJvDBUltimGrid
      Left = 0
      Top = 121
      Width = 949
      Height = 194
      Align = alClient
      BorderStyle = bsNone
      DataSource = srcProbe
      Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgAlwaysShowSelection, dgConfirmDelete, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
      TabOrder = 1
      TitleFont.Charset = DEFAULT_CHARSET
      TitleFont.Color = clWindowText
      TitleFont.Height = -11
      TitleFont.Name = 'Tahoma'
      TitleFont.Style = []
      OnDrawColumnCell = grdProbeDrawColumnCell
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
          FieldName = 'CALC_PI'
          Title.Caption = 'PI'
          Width = 65
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'Calc_PI_Datum'
          Title.Caption = 'PI-Datum'
          Width = 60
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'Produkt'
          Width = 120
          Visible = True
        end>
    end
    object JvPanel3: TJvPanel
      Left = 0
      Top = 320
      Width = 949
      Height = 670
      Align = alBottom
      BevelOuter = bvNone
      TabOrder = 2
      object JvPageControl1: TJvPageControl
        Left = 0
        Top = 0
        Width = 949
        Height = 670
        ActivePage = TabSheet1
        Align = alClient
        TabOrder = 0
        object TabSheet1: TTabSheet
          Caption = 'Probe'
          object Label7: TLabel
            Left = 327
            Top = 10
            Width = 39
            Height = 13
            Caption = 'Struktur'
          end
          object Label8: TLabel
            Left = 327
            Top = 32
            Width = 44
            Height = 13
            Caption = 'Charge 1'
          end
          object Label9: TLabel
            Left = 327
            Top = 55
            Width = 44
            Height = 13
            Caption = 'Charge 2'
          end
          object Label10: TLabel
            Left = 327
            Top = 78
            Width = 44
            Height = 13
            Caption = 'Charge 3'
          end
          object Label11: TLabel
            Left = 327
            Top = 188
            Width = 25
            Height = 13
            Caption = 'Infos'
          end
          object Label12: TLabel
            Left = 327
            Top = 95
            Width = 70
            Height = 13
            Caption = 'PA-Bemerkung'
          end
          object DBMemo1: TDBMemo
            Left = 403
            Top = 95
            Width = 460
            Height = 89
            DataField = 'PaBemerkung'
            DataSource = srcProbe
            ScrollBars = ssBoth
            TabOrder = 0
          end
          object JvEdit2: TJvEdit
            Left = 403
            Top = 3
            Width = 121
            Height = 21
            TabOrder = 1
            DataConnector.DataSource = srcProbe
            DataConnector.DataField = 'StrukturKey'
          end
          object JvPanel4: TJvPanel
            Left = 0
            Top = 0
            Width = 313
            Height = 642
            Align = alLeft
            BevelOuter = bvNone
            TabOrder = 2
            object roKunden: TJvRollOut
              Left = 0
              Top = 0
              Width = 313
              Height = 642
              Align = alClient
              Caption = 'Kunden'
              Placement = plLeft
              TabOrder = 0
              FAWidth = 313
              FAHeight = 642
              FCWidth = 22
              FCHeight = 22
              object JvGroupBox1: TJvGroupBox
                AlignWithMargins = True
                Left = 24
                Top = 164
                Width = 285
                Height = 74
                Align = alTop
                Caption = 'Kunde 2'
                TabOrder = 0
                object Label1: TLabel
                  Left = 16
                  Top = 24
                  Width = 39
                  Height = 13
                  Caption = 'Nummer'
                end
                object Label2: TLabel
                  Left = 16
                  Top = 46
                  Width = 26
                  Height = 13
                  Caption = 'Firma'
                end
                object JvEdit1: TJvEdit
                  Left = 61
                  Top = 17
                  Width = 214
                  Height = 21
                  TabOrder = 0
                  DataConnector.DataSource = srcProbe
                  DataConnector.DataField = 'Kundennummer2'
                end
                object JvEdit3: TJvEdit
                  Left = 61
                  Top = 40
                  Width = 214
                  Height = 21
                  TabOrder = 1
                  DataConnector.DataSource = srcProbe
                  DataConnector.DataField = 'K2Firma'
                end
              end
              object JvGroupBox2: TJvGroupBox
                AlignWithMargins = True
                Left = 24
                Top = 84
                Width = 285
                Height = 74
                Align = alTop
                Caption = 'Kunde 1'
                TabOrder = 1
                object Label3: TLabel
                  Left = 16
                  Top = 24
                  Width = 39
                  Height = 13
                  Caption = 'Nummer'
                end
                object Label4: TLabel
                  Left = 16
                  Top = 46
                  Width = 26
                  Height = 13
                  Caption = 'Firma'
                end
                object JvEdit4: TJvEdit
                  Left = 61
                  Top = 17
                  Width = 214
                  Height = 21
                  TabOrder = 0
                  DataConnector.DataSource = srcProbe
                  DataConnector.DataField = 'Kundennummer1'
                end
                object JvEdit5: TJvEdit
                  Left = 61
                  Top = 40
                  Width = 214
                  Height = 21
                  TabOrder = 1
                  DataConnector.DataSource = srcProbe
                  DataConnector.DataField = 'K1Firma'
                end
              end
              object JvGroupBox3: TJvGroupBox
                AlignWithMargins = True
                Left = 24
                Top = 4
                Width = 285
                Height = 74
                Align = alTop
                Caption = 'Kunde 0'
                TabOrder = 2
                object Label5: TLabel
                  Left = 16
                  Top = 24
                  Width = 39
                  Height = 13
                  Caption = 'Nummer'
                end
                object Label6: TLabel
                  Left = 16
                  Top = 46
                  Width = 26
                  Height = 13
                  Caption = 'Firma'
                end
                object JvEdit6: TJvEdit
                  Left = 61
                  Top = 17
                  Width = 214
                  Height = 21
                  TabOrder = 0
                  DataConnector.DataSource = srcProbe
                  DataConnector.DataField = 'Kundennummer0'
                end
                object JvEdit7: TJvEdit
                  Left = 61
                  Top = 40
                  Width = 214
                  Height = 21
                  TabOrder = 1
                  DataConnector.DataSource = srcProbe
                  DataConnector.DataField = 'K0Firma'
                end
              end
            end
          end
          object JvEdit8: TJvEdit
            Left = 403
            Top = 26
            Width = 460
            Height = 21
            TabOrder = 3
            DataConnector.DataSource = srcProbe
            DataConnector.DataField = 'Charge1'
          end
          object JvEdit9: TJvEdit
            Left = 403
            Top = 49
            Width = 460
            Height = 21
            TabOrder = 4
            DataConnector.DataSource = srcProbe
            DataConnector.DataField = 'Charge2'
          end
          object JvEdit10: TJvEdit
            Left = 403
            Top = 72
            Width = 460
            Height = 21
            TabOrder = 5
            DataConnector.DataSource = srcProbe
            DataConnector.DataField = 'Charge3'
          end
          object DBMemo2: TDBMemo
            Left = 403
            Top = 186
            Width = 460
            Height = 89
            DataField = 'Infos'
            DataSource = srcProbe
            ScrollBars = ssBoth
            TabOrder = 6
          end
        end
        object TabSheet2: TTabSheet
          Caption = 'Probe-Pr'#252'fauftrag'
          ImageIndex = 1
          ExplicitLeft = 0
          ExplicitTop = 0
          ExplicitWidth = 0
          ExplicitHeight = 0
        end
        object TabSheet3: TTabSheet
          Caption = 'Pr'#252'f'
          ImageIndex = 2
          ExplicitLeft = 0
          ExplicitTop = 0
          ExplicitWidth = 0
          ExplicitHeight = 0
        end
      end
    end
  end
  object srcProbe: TJvDataSource
    Left = 360
    Top = 176
  end
end
