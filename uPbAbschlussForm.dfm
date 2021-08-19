object PbAbschlussForm: TPbAbschlussForm
  Left = 0
  Top = 0
  Caption = 'Proben-Analysen abschliessen'
  ClientHeight = 636
  ClientWidth = 895
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  PixelsPerInch = 96
  TextHeight = 13
  object JvPanel1: TJvPanel
    AlignWithMargins = True
    Left = 10
    Top = 10
    Width = 875
    Height = 616
    Margins.Left = 10
    Margins.Top = 10
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object JvPanel2: TJvPanel
      Left = 0
      Top = 0
      Width = 875
      Height = 575
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 0
      object Grid: TJvDBUltimGrid
        Left = 0
        Top = 0
        Width = 875
        Height = 550
        Align = alClient
        BorderStyle = bsNone
        DataSource = srcAbschluss
        Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgConfirmDelete, dgCancelOnExit]
        ParentColor = True
        TabOrder = 0
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -11
        TitleFont.Name = 'Tahoma'
        TitleFont.Style = []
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
            FieldName = 'NurDatei'
            ImeName = 'NurDatei'
            ReadOnly = True
            Title.Caption = 'Dateiname'
            Width = 277
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'PI'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'PB'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'KundeNr'
            Title.Caption = 'Kunde-Nr.'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'KundeName'
            Title.Caption = 'Kunde'
            Width = 150
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'Vorname'
            ReadOnly = True
            Title.Caption = 'Versender-Vorname'
            Width = 100
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'Nachname'
            ReadOnly = True
            Title.Caption = 'Versender-Nachname'
            Width = 110
            Visible = True
          end>
        Delphi2010OptionsMigrated = True
      end
      object JvDBNavigator1: TJvDBNavigator
        Left = 0
        Top = 550
        Width = 875
        Height = 25
        DataSource = srcAbschluss
        VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast, nbDelete]
        Align = alBottom
        Kind = dbnHorizontal
        TabOrder = 1
      end
    end
    object JvPanel3: TJvPanel
      Left = 0
      Top = 575
      Width = 875
      Height = 41
      Align = alBottom
      BevelOuter = bvNone
      TabOrder = 1
      DesignSize = (
        875
        41)
      object JvPanel4: TJvPanel
        Left = 353
        Top = 6
        Width = 168
        Height = 41
        Anchors = []
        BevelOuter = bvNone
        TabOrder = 0
        DesignSize = (
          168
          41)
        object btnAbschluss: TJvBitBtn
          Left = 9
          Top = 8
          Width = 75
          Height = 25
          Anchors = []
          Caption = 'Abschliessen'
          ModalResult = 1
          TabOrder = 0
          OnClick = btnAbschlussClick
        end
        object JvBitBtn2: TJvBitBtn
          Left = 84
          Top = 8
          Width = 75
          Height = 25
          Anchors = []
          Caption = 'Abbruch'
          ModalResult = 2
          TabOrder = 1
        end
      end
    end
  end
  object srcAbschluss: TJvDataSource
    Left = 168
    Top = 168
  end
end
