object PbVersandMitarbeiterForm: TPbVersandMitarbeiterForm
  Left = 0
  Top = 0
  Caption = 'Daten von Kollegen'
  ClientHeight = 350
  ClientWidth = 280
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object JvPanel1: TJvPanel
    AlignWithMargins = True
    Left = 10
    Top = 10
    Width = 260
    Height = 340
    Margins.Left = 10
    Margins.Top = 10
    Margins.Right = 10
    Margins.Bottom = 0
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object JvPanel2: TJvPanel
      Left = 0
      Top = 279
      Width = 260
      Height = 61
      Margins.Left = 10
      Margins.Top = 10
      Margins.Right = 10
      Margins.Bottom = 0
      Align = alBottom
      Anchors = []
      BevelOuter = bvNone
      TabOrder = 0
      DesignSize = (
        260
        61)
      object btnAbschluss: TJvBitBtn
        Left = 49
        Top = 31
        Width = 81
        Height = 25
        Anchors = []
        Caption = 'Ok'
        ModalResult = 1
        TabOrder = 0
        OnClick = btnAbschlussClick
      end
      object JvBitBtn2: TJvBitBtn
        Left = 130
        Top = 31
        Width = 81
        Height = 25
        Anchors = []
        Caption = 'Abbruch'
        ModalResult = 2
        TabOrder = 1
      end
      object JvBitBtn1: TJvBitBtn
        Left = 49
        Top = 6
        Width = 81
        Height = 25
        Caption = 'Alle ausw'#228'hlen'
        TabOrder = 2
        OnClick = JvBitBtn1Click
      end
      object JvBitBtn3: TJvBitBtn
        Left = 130
        Top = 6
        Width = 81
        Height = 25
        Caption = 'Alle abw'#228'hlen'
        TabOrder = 3
        OnClick = JvBitBtn3Click
      end
    end
    object Grid: TJvDBUltimGrid
      Left = 0
      Top = 0
      Width = 260
      Height = 279
      Align = alClient
      BorderStyle = bsNone
      DataSource = srcMitarbeiter
      Options = [dgColumnResize, dgColLines, dgTabs, dgRowSelect, dgAlwaysShowSelection, dgCancelOnExit, dgMultiSelect, dgTitleClick, dgTitleHotTrack]
      ReadOnly = True
      TabOrder = 1
      TitleFont.Charset = DEFAULT_CHARSET
      TitleFont.Color = clWindowText
      TitleFont.Height = -11
      TitleFont.Name = 'Tahoma'
      TitleFont.Style = []
      OnDrawColumnCell = GridDrawColumnCell
      AutoAppend = False
      MultiSelect = True
      OnGetCellParams = GridGetCellParams
      BevelInner = bvNone
      BevelOuter = bvNone
      SelectColumnsDialogStrings.Caption = 'Select columns'
      SelectColumnsDialogStrings.OK = '&OK'
      SelectColumnsDialogStrings.NoSelectionWarning = 'At least one column must be visible!'
      EditControls = <>
      RowsHeight = 16
      TitleRowHeight = 16
      Columns = <
        item
          Expanded = False
          FieldName = 'Vorname'
          Width = 100
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'Nachname'
          Width = 100
          Visible = True
        end>
    end
  end
  object srcMitarbeiter: TJvDataSource
    OnDataChange = srcMitarbeiterDataChange
    Left = 128
    Top = 216
  end
end
