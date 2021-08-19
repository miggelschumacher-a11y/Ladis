object DatenCheckForm: TDatenCheckForm
  Left = 0
  Top = 0
  Caption = 'Daten-Check'
  ClientHeight = 615
  ClientWidth = 960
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
  PixelsPerInch = 96
  TextHeight = 13
  object JvPanel1: TJvPanel
    AlignWithMargins = True
    Left = 10
    Top = 0
    Width = 940
    Height = 605
    Margins.Left = 10
    Margins.Top = 0
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object JvPageControl1: TJvPageControl
      Left = 0
      Top = 0
      Width = 940
      Height = 605
      ActivePage = TabSheet1
      Align = alClient
      TabOrder = 0
      object TabSheet1: TTabSheet
        Caption = 'Mehrfach-Eintr'#228'ge '
        object JvPanel2: TJvPanel
          Left = 0
          Top = 0
          Width = 932
          Height = 81
          Align = alTop
          BevelOuter = bvNone
          TabOrder = 0
          object btnSuchDoppelte: TJvSpeedButton
            Left = 421
            Top = 42
            Width = 57
            Height = 25
            Caption = 'Suchen'
            OnClick = btnSuchDoppelteClick
          end
          object gpbVonDoppelt: TJvGroupBox
            Left = 6
            Top = 1
            Width = 203
            Height = 66
            Caption = 'Von'
            TabOrder = 0
            object JvHTLabel5: TJvHTLabel
              Left = 134
              Top = 21
              Width = 19
              Height = 14
              Caption = 'Lfd.'
              FocusControl = edVonPiDoppelt
            end
            object lbSuchVonPI: TLabel
              Left = 15
              Top = 48
              Width = 70
              Height = 13
              Caption = 'lbSuchVonPI'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -11
              Font.Name = 'Tahoma'
              Font.Style = [fsBold]
              ParentFont = False
              Visible = False
            end
            object JvHTLabel1: TJvHTLabel
              Left = 15
              Top = 21
              Width = 31
              Height = 14
              Caption = 'Datum'
              FocusControl = dapVonDatumDoppelt
            end
            object edVonPiDoppelt: TJvCheckedMaskEdit
              Left = 159
              Top = 18
              Width = 35
              Height = 21
              Checked = False
              EditMask = '9999;1;_'
              MaxLength = 4
              Text = '    '
              TabOrder = 0
              OnChange = edVonPiDoppeltChange
            end
            object dapVonDatumDoppelt: TJvDatePickerEdit
              Left = 49
              Top = 18
              Width = 80
              Height = 21
              AllowNoDate = True
              Checked = True
              TabOrder = 1
              OnExit = dapVonDatumDoppeltExit
            end
          end
          object gpbBisDoppelt: TJvGroupBox
            Left = 212
            Top = 1
            Width = 203
            Height = 66
            Caption = 'Bis'
            TabOrder = 1
            object JvHTLabel2: TJvHTLabel
              Left = 130
              Top = 21
              Width = 19
              Height = 14
              Caption = 'Lfd.'
              FocusControl = edBisPiDoppelt
            end
            object lbSuchBisPI: TLabel
              Left = 15
              Top = 48
              Width = 65
              Height = 13
              Caption = 'lbSuchBisPI'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -11
              Font.Name = 'Tahoma'
              Font.Style = [fsBold]
              ParentFont = False
              Visible = False
            end
            object JvHTLabel3: TJvHTLabel
              Left = 15
              Top = 21
              Width = 31
              Height = 14
              Caption = 'Datum'
              FocusControl = dapBisDatumDoppelt
            end
            object edBisPiDoppelt: TJvCheckedMaskEdit
              Left = 155
              Top = 18
              Width = 35
              Height = 21
              Checked = False
              EditMask = '9999;1;_'
              MaxLength = 4
              Text = '    '
              TabOrder = 0
              OnChange = edBisPiDoppeltChange
            end
            object dapBisDatumDoppelt: TJvDatePickerEdit
              Left = 49
              Top = 18
              Width = 80
              Height = 21
              AllowNoDate = True
              Checked = True
              TabOrder = 1
              OnExit = dapBisDatumDoppeltExit
            end
          end
        end
        object JvPanel3: TJvPanel
          Left = 0
          Top = 536
          Width = 932
          Height = 41
          Align = alBottom
          BevelOuter = bvNone
          TabOrder = 1
          object pbarMehrfachProben: TJvDBProgressBar
            Left = 0
            Top = 24
            Width = 932
            Height = 17
            Align = alBottom
            TabOrder = 0
          end
        end
        object JvPanel4: TJvPanel
          Left = 0
          Top = 81
          Width = 932
          Height = 455
          Align = alClient
          BevelOuter = bvNone
          TabOrder = 2
          ExplicitTop = 41
          ExplicitHeight = 495
          object grdMehrfachProbe: TJvDBUltimGrid
            Left = 0
            Top = 0
            Width = 932
            Height = 455
            Align = alClient
            BorderStyle = bsNone
            DataSource = srcMehrfachProbe
            TabOrder = 0
            TitleFont.Charset = DEFAULT_CHARSET
            TitleFont.Color = clWindowText
            TitleFont.Height = -11
            TitleFont.Name = 'Tahoma'
            TitleFont.Style = []
            BevelInner = bvNone
            BevelOuter = bvNone
            SelectColumnsDialogStrings.Caption = 'Select columns'
            SelectColumnsDialogStrings.OK = '&OK'
            SelectColumnsDialogStrings.NoSelectionWarning = 'At least one column must be visible!'
            EditControls = <>
            RowsHeight = 17
            TitleRowHeight = 17
            Columns = <
              item
                Expanded = False
                FieldName = 'PI'
                Width = 65
                Visible = True
              end
              item
                Expanded = False
                FieldName = 'SatzNr'
                Title.Caption = 'Satz-Nr.'
                Visible = True
              end
              item
                Expanded = False
                FieldName = 'Datei'
                Width = 300
                Visible = True
              end>
          end
        end
      end
    end
  end
  object srcMehrfachProbe: TDataSource
    Left = 152
    Top = 360
  end
end
