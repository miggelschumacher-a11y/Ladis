object FehlerForm: TFehlerForm
  Left = 0
  Top = 0
  Caption = 'Fehler-Info'
  ClientHeight = 646
  ClientWidth = 1337
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  Visible = True
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object JvPanel1: TJvPanel
    AlignWithMargins = True
    Left = 10
    Top = 10
    Width = 1317
    Height = 626
    Margins.Left = 10
    Margins.Top = 10
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object JvSplitter1: TJvSplitter
      Left = 0
      Top = 393
      Width = 1317
      Height = 5
      Cursor = crVSplit
      Align = alBottom
      ExplicitTop = 395
    end
    object JvPanel2: TJvPanel
      Left = 0
      Top = 0
      Width = 1317
      Height = 393
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 0
      ExplicitHeight = 398
      object grdFehler: TJvDBUltimGrid
        Left = 0
        Top = 0
        Width = 1317
        Height = 368
        Align = alClient
        BorderStyle = bsNone
        DataSource = srcFehler
        PopupMenu = popFehlerZeile
        TabOrder = 0
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -11
        TitleFont.Name = 'Tahoma'
        TitleFont.Style = []
        OnDrawColumnCell = grdFehlerDrawColumnCell
        AutoAppend = False
        BevelInner = bvNone
        BevelOuter = bvNone
        SelectColumnsDialogStrings.Caption = 'Select columns'
        SelectColumnsDialogStrings.OK = '&OK'
        SelectColumnsDialogStrings.NoSelectionWarning = 'At least one column must be visible!'
        CanDelete = False
        EditControls = <>
        RowsHeight = 17
        TitleRowHeight = 17
        OnCheckIfBooleanField = grdFehlerCheckIfBooleanField
        Columns = <
          item
            Expanded = False
            FieldName = 'ID'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'PI'
            PopupMenu = popFehlerZeile
            ReadOnly = True
            Width = 70
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'PB'
            PopupMenu = popFehlerZeile
            ReadOnly = True
            Width = 70
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'KundeName'
            PopupMenu = popFehlerZeile
            ReadOnly = True
            Title.Caption = 'Kundename'
            Width = 200
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'KundeNr'
            PopupMenu = popFehlerZeile
            ReadOnly = True
            Title.Caption = 'Kunde-Nr.'
            Width = 65
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'AnalyseNr'
            PopupMenu = popFehlerZeile
            ReadOnly = True
            Title.Caption = 'Analyse-Nr.'
            Width = 65
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'AnalyseBez'
            PopupMenu = popFehlerZeile
            ReadOnly = True
            Title.Caption = 'Analyse-Name'
            Width = 200
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'NurDateinamePB_PDF'
            PopupMenu = popFehlerZeile
            ReadOnly = True
            Title.Caption = 'Pr'#252'fbericht-Dateiname'
            Width = 200
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'DateinameLangePB_PDF'
            Title.Caption = 'Komplett-Dateiname '
            Width = 200
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'DB_ID'
            PopupMenu = popFehlerZeile
            ReadOnly = True
            Title.Caption = 'DB-ID'
            Visible = True
          end
          item
            Alignment = taCenter
            Expanded = False
            FieldName = 'Ok'
            PopupMenu = popFehlerZeile
            Title.Caption = 'Pr'#252'fen'
            Width = 65
            Visible = True
          end>
      end
      object JvDBNavigator1: TJvDBNavigator
        Left = 0
        Top = 368
        Width = 1317
        Height = 25
        DataSource = srcFehler
        VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast]
        Align = alBottom
        Kind = dbnHorizontal
        TabOrder = 1
        ExplicitTop = 373
      end
    end
    object JvPanel3: TJvPanel
      Left = 0
      Top = 398
      Width = 1317
      Height = 228
      Align = alBottom
      BevelOuter = bvNone
      TabOrder = 1
      object DBMemo1: TDBMemo
        AlignWithMargins = True
        Left = 0
        Top = 3
        Width = 1317
        Height = 225
        Margins.Left = 0
        Margins.Right = 0
        Margins.Bottom = 0
        Align = alClient
        DataField = 'FehlerText'
        DataSource = srcFehler
        ReadOnly = True
        ScrollBars = ssBoth
        TabOrder = 0
      end
    end
  end
  object srcFehler: TJvDataSource
    OnActiveChanged = srcFehlerActiveChanged
    Left = 488
    Top = 168
  end
  object popFehlerZeile: TPopupMenu
    Left = 368
    Top = 112
    object mnOeffnePB_PDF: TMenuItem
      Caption = #214'ffne PB-PDF'
      Visible = False
    end
    object ffnePI1: TMenuItem
      Caption = #214'ffne PI'
      OnClick = ffnePI1Click
    end
    object mnOeffneKunde: TMenuItem
      Caption = #214'ffne Kunde'
      OnClick = mnOeffneKundeClick
    end
    object mnOeffneAnalyse: TMenuItem
      Caption = #214'ffne Analyse'
      OnClick = mnOeffneAnalyseClick
    end
    object N2: TMenuItem
      Caption = '-'
    end
    object mnAllePbOk: TMenuItem
      Caption = 'Alle Ok'
      Visible = False
    end
    object mnAlleNichtOk: TMenuItem
      Caption = 'Alle nicht Ok'
      Visible = False
    end
    object N1: TMenuItem
      Caption = '-'
    end
    object mnAlleNochmalPruefen: TMenuItem
      Caption = 'Alle nochmal pr'#252'fen '
      Visible = False
    end
    object mnExtra01: TMenuItem
      Caption = 'Extra01'
      Visible = False
    end
  end
end
