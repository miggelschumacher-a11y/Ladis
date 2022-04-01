object ProbenBrow: TProbenBrow
  Left = 0
  Top = 0
  Caption = 'Proben'
  ClientHeight = 665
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
  PixelsPerInch = 96
  TextHeight = 13
  object JvPanel1: TJvPanel
    AlignWithMargins = True
    Left = 10
    Top = 0
    Width = 949
    Height = 655
    Margins.Left = 10
    Margins.Top = 0
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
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
      Height = 534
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
          Width = 60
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
        end
        item
          Expanded = False
          Visible = True
        end
        item
          Expanded = False
          Visible = True
        end
        item
          Expanded = False
          Visible = True
        end>
    end
  end
  object srcProbe: TJvDataSource
    Left = 448
    Top = 264
  end
end
