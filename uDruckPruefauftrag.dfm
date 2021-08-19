object DruckPruefauftrag: TDruckPruefauftrag
  Left = 0
  Top = 0
  Caption = 'DruckPruefauftrag'
  ClientHeight = 402
  ClientWidth = 456
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  OnDestroy = FormDestroy
  PixelsPerInch = 96
  TextHeight = 13
  object frxPreview1: TfrxPreview
    Left = 0
    Top = 0
    Width = 456
    Height = 402
    Align = alClient
    OutlineVisible = False
    OutlineWidth = 120
    ThumbnailVisible = False
    UseReportHints = True
  end
  object ExportPDF: TfrxPDFExport
    FileName = 'PruefauftragExp.pdf'
    UseFileCache = True
    ShowProgress = True
    OverwritePrompt = False
    DataOnly = False
    OpenAfterExport = True
    PrintOptimized = False
    Outline = False
    Background = False
    HTMLTags = True
    Author = 'FastReport'
    Subject = 'PDF export'
    ProtectionFlags = [ePrint, eModify, eCopy, eAnnot]
    HideToolbar = False
    HideMenubar = False
    HideWindowUI = False
    FitWindow = True
    CenterWindow = False
    PrintScaling = False
    Left = 176
    Top = 32
  end
  object Report: TfrxReport
    Version = '4.12.2'
    DotMatrixReport = False
    IniFile = '\Software\Fast Reports'
    OldStyleProgress = True
    Preview = frxPreview1
    PreviewOptions.Buttons = [pbPrint, pbLoad, pbSave, pbExport, pbZoom, pbFind, pbOutline, pbPageSetup, pbTools, pbEdit, pbNavigator, pbExportQuick]
    PreviewOptions.Zoom = 1.000000000000000000
    PrintOptions.Printer = 'Default'
    PrintOptions.PrintOnSheet = 0
    ReportOptions.CreateDate = 43997.624119664400000000
    ReportOptions.LastChange = 43999.365615474500000000
    ScriptLanguage = 'PascalScript'
    ScriptText.Strings = (
      'begin'
      ''
      'end.')
    Left = 112
    Top = 32
    Datasets = <
      item
        DataSet = repAnalyseData
        DataSetName = 'AnalyseData'
      end
      item
        DataSet = repKopfData
        DataSetName = 'KopfData'
      end
      item
        DataSet = udsSummenData
        DataSetName = 'SummenData'
      end
      item
        DataSet = repWD_Data
        DataSetName = 'WD_Data'
      end>
    Variables = <>
    Style = <>
    object Data: TfrxDataPage
      Height = 1000.000000000000000000
      Width = 1000.000000000000000000
    end
    object Page1: TfrxReportPage
      PaperWidth = 210.000000000000000000
      PaperHeight = 297.000000000000000000
      PaperSize = 9
      LeftMargin = 10.000000000000000000
      RightMargin = 10.000000000000000000
      TopMargin = 10.000000000000000000
      BottomMargin = 10.000000000000000000
      object MasterData1: TfrxMasterData
        Height = 18.897637795275600000
        Top = 306.141930000000000000
        Width = 718.110700000000000000
        DataSet = repKopfData
        DataSetName = 'KopfData'
        RowCount = 0
        object Line29: TfrxLineView
          Left = 41.574803150000000000
          Height = 18.141732280000000000
          ShowHint = False
          StretchMode = smMaxHeight
          Frame.Typ = [ftLeft]
        end
        object Line30: TfrxLineView
          Left = 122.078740160000000000
          Height = 18.141732283464600000
          ShowHint = False
          StretchMode = smMaxHeight
          Frame.Typ = [ftLeft]
        end
        object Line31: TfrxLineView
          Left = 290.267716540000000000
          Height = 18.141732283464600000
          ShowHint = False
          StretchMode = smMaxHeight
          Frame.Typ = [ftLeft]
        end
        object Line32: TfrxLineView
          Left = 546.141732280000000000
          Height = 18.141732280000000000
          ShowHint = False
          StretchMode = smMaxHeight
          Frame.Typ = [ftLeft]
        end
        object Memo8: TfrxMemoView
          Left = 4.000000000000000000
          Top = 0.779530000000022500
          Width = 34.015770000000000000
          Height = 11.338590000000000000
          ShowHint = False
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -11
          Font.Name = 'Arial'
          Font.Style = []
          Memo.UTF8W = (
            'lfd.Nr.')
          ParentFont = False
        end
        object Memo9: TfrxMemoView
          Left = 44.149660000000000000
          Top = 0.779530000000022500
          Width = 60.472480000000000000
          Height = 11.338590000000000000
          ShowHint = False
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -11
          Font.Name = 'Arial'
          Font.Style = []
          Memo.UTF8W = (
            'Unsere Nr.')
          ParentFont = False
        end
        object Memo10: TfrxMemoView
          Left = 125.063080000000000000
          Top = 0.779530000000022500
          Width = 147.401670000000000000
          Height = 15.118120000000000000
          ShowHint = False
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -11
          Font.Name = 'Arial'
          Font.Style = []
          Memo.UTF8W = (
            'Probenbez. Auftraggeber')
          ParentFont = False
        end
        object Memo11: TfrxMemoView
          Left = 294.803340000000000000
          Top = 0.779530000000022500
          Width = 147.401670000000000000
          Height = 15.118120000000000000
          ShowHint = False
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -11
          Font.Name = 'Arial'
          Font.Style = []
          Memo.UTF8W = (
            'Pr'#252'fauftrag')
          ParentFont = False
        end
        object Memo12: TfrxMemoView
          Left = 547.141732280000000000
          Top = 0.779530000000022500
          Width = 147.401670000000000000
          Height = 15.118120000000000000
          ShowHint = False
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -11
          Font.Name = 'Arial'
          Font.Style = []
          Memo.UTF8W = (
            'Wenn-Dann')
          ParentFont = False
        end
        object Line8: TfrxLineView
          Align = baWidth
          Width = 718.110700000000000000
          ShowHint = False
          Frame.Typ = [ftTop]
        end
        object Line9: TfrxLineView
          Align = baWidth
          Top = 18.118119999999980000
          Width = 718.110700000000000000
          ShowHint = False
          Frame.Typ = [ftTop]
        end
        object Line10: TfrxLineView
          Align = baLeft
          Height = 18.141732280000000000
          ShowHint = False
          StretchMode = smMaxHeight
          Frame.Typ = [ftLeft]
        end
        object Line11: TfrxLineView
          Align = baRight
          Left = 718.110700000000000000
          Height = 18.141732280000000000
          ShowHint = False
          StretchMode = smMaxHeight
          Frame.Typ = [ftLeft]
        end
      end
      object DetailData1: TfrxDetailData
        Height = 17.007874020000000000
        Top = 347.716760000000000000
        Width = 718.110700000000000000
        DataSet = repAnalyseData
        DataSetName = 'AnalyseData'
        RowCount = 0
        Stretched = True
        object repKopfDataID1: TfrxMemoView
          Width = 41.574830000000000000
          Height = 15.118110236220500000
          ShowHint = False
          DataField = 'ID'
          DataSet = repKopfData
          DataSetName = 'KopfData'
          Memo.UTF8W = (
            '[KopfData."ID"]')
          SuppressRepeated = True
        end
        object repDetailDataAnalyseNr: TfrxMemoView
          Left = 290.378170000000000000
          Width = 75.590600000000000000
          Height = 15.118110236220500000
          ShowHint = False
          DataField = 'AnalyseNr'
          DataSet = repAnalyseData
          DataSetName = 'AnalyseData'
          Memo.UTF8W = (
            '[AnalyseData."AnalyseNr"]')
        end
        object repDetailDataAnalyseBez: TfrxMemoView
          Left = 367.527830000000000000
          Width = 166.299173540000000000
          Height = 15.118110240000000000
          ShowHint = False
          DataField = 'AnalyseBez'
          DataSet = repAnalyseData
          DataSetName = 'AnalyseData'
          Memo.UTF8W = (
            '[AnalyseData."AnalyseBez"]')
        end
        object repDetailDataPI: TfrxMemoView
          Left = 42.149660000000000000
          Width = 79.370130000000000000
          Height = 15.118110240000000000
          ShowHint = False
          DataField = 'PI'
          DataSet = repAnalyseData
          DataSetName = 'AnalyseData'
          Memo.UTF8W = (
            '[AnalyseData."PI"]')
          SuppressRepeated = True
        end
        object repDetailDataProbenbez01: TfrxMemoView
          Left = 122.519790000000000000
          Width = 166.299320000000000000
          Height = 15.118110240000000000
          ShowHint = False
          DataField = 'Probenbez01'
          DataSet = repAnalyseData
          DataSetName = 'AnalyseData'
          Memo.UTF8W = (
            '[AnalyseData."Probenbez01"]')
          SuppressRepeated = True
        end
        object Line1: TfrxLineView
          Left = 546.141732280000000000
          Height = 17.007874020000000000
          ShowHint = False
          StretchMode = smMaxHeight
          Frame.Typ = [ftLeft]
        end
        object Line2: TfrxLineView
          Height = 17.007874015748000000
          ShowHint = False
          StretchMode = smMaxHeight
          Frame.Typ = [ftLeft]
        end
        object Line3: TfrxLineView
          Left = 121.944960000000000000
          Height = 17.007874020000000000
          ShowHint = False
          StretchMode = smMaxHeight
          Frame.Typ = [ftLeft]
        end
        object Line4: TfrxLineView
          Align = baLeft
          Height = 17.007874015748000000
          ShowHint = False
          StretchMode = smMaxHeight
          Frame.Typ = [ftLeft]
        end
        object Line5: TfrxLineView
          Left = 290.244280000000000000
          Height = 17.007874020000000000
          ShowHint = False
          StretchMode = smMaxHeight
          Frame.Typ = [ftLeft]
        end
        object Line6: TfrxLineView
          Align = baRight
          Left = 718.110700000000000000
          Height = 17.007874015748000000
          ShowHint = False
          StretchMode = smMaxHeight
          Frame.Typ = [ftLeft]
        end
        object Line7: TfrxLineView
          Left = 41.574830000000000000
          Height = 17.007874020000000000
          ShowHint = False
          StretchMode = smMaxHeight
          Frame.Typ = [ftLeft]
        end
        object Line17: TfrxLineView
          Left = 534.693260000000000000
          Height = 17.007874020000000000
          ShowHint = False
          StretchMode = smMaxHeight
          Frame.Typ = [ftLeft]
        end
        object Line18: TfrxLineView
          Left = 290.244280000000000000
          Top = 17.007874015747970000
          Width = 255.118110240000000000
          ShowHint = False
          Frame.Typ = [ftTop]
        end
      end
      object PageHeader1: TfrxPageHeader
        Height = 196.535560000000000000
        Top = 49.133890000000000000
        Width = 718.110700000000000000
        object BarCode1: TfrxBarCodeView
          Left = 3.779530000000000000
          Top = 3.779530000000001000
          Width = 123.000000000000000000
          Height = 34.015770000000010000
          ShowHint = False
          BarType = bcCode128A
          Rotation = 0
          Text = '12345678'
          WideBarRatio = 2.000000000000000000
          Zoom = 1.000000000000000000
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -12
          Font.Name = 'Arial'
          Font.Style = []
        end
        object Memo1: TfrxMemoView
          Left = 7.559060000000000000
          Top = 49.133890000000000000
          Width = 94.488250000000000000
          Height = 18.897650000000000000
          ShowHint = False
          Memo.UTF8W = (
            'Kundenk'#252'rzel')
        end
        object repKopfDataAuftraggeber01: TfrxMemoView
          Left = 7.559060000000000000
          Top = 83.149659999999900000
          Width = 400.630180000000000000
          Height = 18.897650000000000000
          ShowHint = False
          DataField = 'Auftraggeber01'
          DataSet = repKopfData
          DataSetName = 'KopfData'
          Memo.UTF8W = (
            '[KopfData."Auftraggeber01"]')
        end
        object repKopfDataAuftraggeber02: TfrxMemoView
          Left = 7.559060000000000000
          Top = 105.826840000000000000
          Width = 400.630180000000000000
          Height = 18.897650000000000000
          ShowHint = False
          DataField = 'Auftraggeber02'
          DataSet = repKopfData
          DataSetName = 'KopfData'
          Memo.UTF8W = (
            '[KopfData."Auftraggeber02"]')
        end
      end
      object ReportTitle1: TfrxReportTitle
        Height = 7.559060000000000000
        Top = 18.897650000000000000
        Width = 718.110700000000000000
      end
      object ColumnFooter1: TfrxColumnFooter
        Height = 26.456710000000000000
        Top = 468.661720000000000000
        Width = 718.110700000000000000
        object Line16: TfrxLineView
          Align = baWidth
          Width = 718.110700000000000000
          ShowHint = False
          Frame.Typ = [ftTop]
        end
      end
      object DetailData2: TfrxDetailData
        Height = 17.007874020000000000
        Top = 389.291590000000000000
        Width = 718.110700000000000000
        DataSet = repWD_Data
        DataSetName = 'WD_Data'
        RowCount = 0
        Stretched = True
        object WD_DataAnalyseNr: TfrxMemoView
          Left = 547.811380000000000000
          Width = 66.141732280000000000
          Height = 18.897650000000000000
          ShowHint = False
          DataField = 'AnalyseNr'
          DataSet = repWD_Data
          DataSetName = 'WD_Data'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Memo.UTF8W = (
            '[WD_Data."AnalyseNr"]')
          ParentFont = False
        end
        object WD_DataAnalyseBez: TfrxMemoView
          Left = 615.740570000000000000
          Width = 102.425196850000000000
          Height = 18.897650000000000000
          ShowHint = False
          StretchMode = smMaxHeight
          DataField = 'AnalyseBez'
          DataSet = repWD_Data
          DataSetName = 'WD_Data'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Memo.UTF8W = (
            '[WD_Data."AnalyseBez"]')
          ParentFont = False
          WordBreak = True
        end
        object Line19: TfrxLineView
          Left = 546.141732280000000000
          Height = 17.007874020000000000
          ShowHint = False
          StretchMode = smMaxHeight
          Frame.Typ = [ftLeft]
        end
        object Line20: TfrxLineView
          Align = baRight
          Left = 718.110700000000000000
          Height = 17.007874020000000000
          ShowHint = False
          StretchMode = smMaxHeight
          Frame.Typ = [ftLeft]
        end
        object Line21: TfrxLineView
          Left = 534.425196850394000000
          Width = 184.062992125984000000
          ShowHint = False
          Frame.Typ = [ftTop]
        end
        object Line22: TfrxLineView
          Left = 534.693260000000000000
          Height = 17.007874020000000000
          ShowHint = False
          StretchMode = smMaxHeight
          Frame.Typ = [ftLeft]
        end
        object Line23: TfrxLineView
          Left = 290.244280000000000000
          Height = 17.007874020000000000
          ShowHint = False
          StretchMode = smMaxHeight
          Frame.Typ = [ftLeft]
        end
        object Line24: TfrxLineView
          Left = 121.944960000000000000
          Height = 17.007874020000000000
          ShowHint = False
          StretchMode = smMaxHeight
          Frame.Typ = [ftLeft]
        end
        object Line25: TfrxLineView
          Left = 41.574830000000000000
          Height = 17.007874020000000000
          ShowHint = False
          StretchMode = smMaxHeight
          Frame.Typ = [ftLeft]
        end
        object Line26: TfrxLineView
          Align = baLeft
          Height = 17.007874020000000000
          ShowHint = False
          StretchMode = smMaxHeight
          Frame.Typ = [ftLeft]
        end
      end
      object ReportSummary1: TfrxReportSummary
        Height = 49.133890000000000000
        Top = 517.795610000000000000
        Width = 718.110700000000000000
        Stretched = True
        object SummenDataSummen: TfrxMemoView
          Align = baWidth
          Top = 22.338589999999960000
          Width = 718.110700000000000000
          Height = 22.677180000000000000
          ShowHint = False
          StretchMode = smMaxHeight
          DataField = 'Summen'
          DataSet = udsSummenData
          DataSetName = 'SummenData'
          Memo.UTF8W = (
            '[SummenData."Summen"]')
        end
        object Memo2: TfrxMemoView
          Width = 94.488250000000000000
          Height = 18.897650000000000000
          ShowHint = False
          Memo.UTF8W = (
            'Summen:')
        end
      end
      object PageFooter1: TfrxPageFooter
        Height = 22.677180000000000000
        Top = 589.606680000000000000
        Width = 718.110700000000000000
        PrintOnLastPage = False
        object SysMemo1: TfrxSysMemoView
          Left = 7.559060000000000000
          Width = 94.488250000000000000
          Height = 18.897650000000000000
          ShowHint = False
        end
      end
    end
  end
  object repKopfData: TfrxDBDataset
    UserName = 'KopfData'
    CloseDataSource = False
    OpenDataSource = False
    DataSet = dsKopf
    BCDToCurrency = False
    Left = 112
    Top = 88
  end
  object repAnalyseData: TfrxDBDataset
    UserName = 'AnalyseData'
    CloseDataSource = False
    OpenDataSource = False
    DataSet = dsAnalyse
    BCDToCurrency = False
    Left = 112
    Top = 136
  end
  object dsKopf: TClientDataSet
    Active = True
    Aggregates = <>
    FieldDefs = <
      item
        Name = 'PruefauftragNr'
        DataType = ftInteger
      end
      item
        Name = 'Auftraggeber01'
        DataType = ftString
        Size = 50
      end
      item
        Name = 'Auftraggeber02'
        DataType = ftString
        Size = 50
      end
      item
        Name = 'Auftraggeber03'
        DataType = ftString
        Size = 50
      end
      item
        Name = 'Auftraggeber04'
        DataType = ftString
        Size = 50
      end
      item
        Name = 'Auftraggeber05'
        DataType = ftString
        Size = 20
      end
      item
        Name = 'Auftraggeber06'
        DataType = ftString
        Size = 50
      end
      item
        Name = 'KundeNr'
        DataType = ftInteger
      end
      item
        Name = 'Sachbearbeiter'
        DataType = ftString
        Size = 20
      end
      item
        Name = 'KundeAuftragNr'
        DataType = ftString
        Size = 20
      end
      item
        Name = 'ID'
        Attributes = [faReadonly]
        DataType = ftAutoInc
      end
      item
        Name = 'PruefauftragNrCalc'
        DataType = ftString
        Size = 30
      end>
    IndexDefs = <
      item
        Name = 'dsKopfIndex1'
        Fields = 'ID'
      end>
    IndexName = 'dsKopfIndex1'
    Params = <>
    StoreDefs = True
    Left = 176
    Top = 88
    Data = {
      B60100009619E0BD01000000180000000C000000000003000000B6010E507275
      6566617566747261674E7204000100000000000E417566747261676765626572
      303101004900000001000557494454480200020032000E417566747261676765
      626572303201004900000001000557494454480200020032000E417566747261
      676765626572303301004900000001000557494454480200020032000E417566
      747261676765626572303401004900000001000557494454480200020032000E
      4175667472616767656265723035010049000000010005574944544802000200
      14000E4175667472616767656265723036010049000000010005574944544802
      0002003200074B756E64654E7204000100000000000E53616368626561726265
      6974657201004900000001000557494454480200020014000E4B756E64654175
      66747261674E7201004900000001000557494454480200020014000249440400
      01000200010007535542545950450200490008004175746F696E630012507275
      6566617566747261674E7243616C630100490000000100055749445448020002
      001E0001000C4155544F494E4356414C55450400010001000000}
    object dsKopfPruefauftragNr: TIntegerField
      FieldName = 'PruefauftragNr'
    end
    object dsKopfAuftraggeber01: TStringField
      FieldName = 'Auftraggeber01'
      Size = 50
    end
    object dsKopfAuftraggeber02: TStringField
      FieldName = 'Auftraggeber02'
      Size = 50
    end
    object dsKopfAuftraggeber03: TStringField
      FieldName = 'Auftraggeber03'
      Size = 50
    end
    object dsKopfAuftraggeber04: TStringField
      FieldName = 'Auftraggeber04'
      Size = 50
    end
    object dsKopfAuftraggeber05: TStringField
      FieldName = 'Auftraggeber05'
    end
    object dsKopfAuftraggeber06: TStringField
      FieldName = 'Auftraggeber06'
      Size = 50
    end
    object dsKopfKundeNr: TIntegerField
      FieldName = 'KundeNr'
    end
    object dsKopfSachbearbeiter: TStringField
      FieldName = 'Sachbearbeiter'
    end
    object dsKopfKundeAuftragNr: TStringField
      FieldName = 'KundeAuftragNr'
    end
    object dsKopfID: TAutoIncField
      FieldName = 'ID'
    end
    object dsKopfPruefauftragNrCalc: TStringField
      FieldKind = fkCalculated
      FieldName = 'PruefauftragNrCalc'
      Size = 30
      Calculated = True
    end
  end
  object dsAnalyse: TClientDataSet
    Active = True
    Aggregates = <>
    FieldDefs = <
      item
        Name = 'LfdNr'
        DataType = ftInteger
      end
      item
        Name = 'PI'
        DataType = ftString
        Size = 20
      end
      item
        Name = 'Probenbez01'
        DataType = ftString
        Size = 100
      end
      item
        Name = 'Probenbez02'
        DataType = ftString
        Size = 100
      end
      item
        Name = 'Probenbez03'
        DataType = ftString
        Size = 100
      end
      item
        Name = 'AnalyseNr'
        DataType = ftInteger
      end
      item
        Name = 'AnalyseBez'
        DataType = ftString
        Size = 50
      end
      item
        Name = 'WD_AnalyseNr'
        DataType = ftInteger
      end
      item
        Name = 'WD_AnalyseBez'
        DataType = ftString
        Size = 50
      end
      item
        Name = 'ID'
        Attributes = [faReadonly]
        DataType = ftAutoInc
      end
      item
        Name = 'RefKopf'
        DataType = ftInteger
      end
      item
        Name = 'ULfdNr'
        DataType = ftInteger
      end>
    IndexDefs = <
      item
        Name = 'dsDetailIndex1'
        Fields = 'RefKopf;ULfdnr'
      end>
    IndexName = 'dsDetailIndex1'
    Params = <>
    StoreDefs = True
    Left = 176
    Top = 140
    Data = {
      5C0100009619E0BD01000000180000000C0000000000030000005C01054C6664
      4E72040001000000000002504901004900000001000557494454480200020014
      000B50726F62656E62657A303101004900000001000557494454480200020064
      000B50726F62656E62657A303201004900000001000557494454480200020064
      000B50726F62656E62657A303301004900000001000557494454480200020064
      0009416E616C7973654E7204000100000000000A416E616C79736542657A0100
      4900000001000557494454480200020032000C57445F416E616C7973654E7204
      000100000000000D57445F416E616C79736542657A0100490000000100055749
      4454480200020032000249440400010002000100075355425459504502004900
      08004175746F696E6300075265664B6F7066040001000000000006554C66644E
      72040001000000000001000C4155544F494E4356414C55450400010001000000}
    object dsAnalyseLfdNr: TIntegerField
      FieldName = 'LfdNr'
    end
    object dsAnalysePI: TStringField
      FieldName = 'PI'
    end
    object dsAnalyseProbenbez01: TStringField
      FieldName = 'Probenbez01'
      Size = 100
    end
    object dsAnalyseProbenbez02: TStringField
      FieldName = 'Probenbez02'
      Size = 100
    end
    object dsAnalyseProbenbez03: TStringField
      FieldName = 'Probenbez03'
      Size = 100
    end
    object dsAnalyseAnalyseNr: TIntegerField
      FieldName = 'AnalyseNr'
    end
    object dsAnalyseAnalyseBez: TStringField
      FieldName = 'AnalyseBez'
      Size = 50
    end
    object dsAnalyseID: TAutoIncField
      FieldName = 'ID'
    end
    object dsAnalyseRefKopf: TIntegerField
      FieldName = 'RefKopf'
    end
    object dsAnalyseULfdnr: TIntegerField
      FieldName = 'ULfdnr'
    end
  end
  object srcKopf: TDataSource
    DataSet = dsKopf
    Left = 256
    Top = 88
  end
  object srcDetail: TDataSource
    DataSet = dsAnalyse
    Left = 256
    Top = 136
  end
  object dsWD: TClientDataSet
    Active = True
    Aggregates = <>
    FieldDefs = <
      item
        Name = 'ID'
        Attributes = [faReadonly]
        DataType = ftAutoInc
      end
      item
        Name = 'RefKopf'
        DataType = ftInteger
      end
      item
        Name = 'AnalyseNr'
        DataType = ftInteger
      end
      item
        Name = 'AnalyseBez'
        DataType = ftString
        Size = 50
      end>
    IndexDefs = <>
    Params = <>
    StoreDefs = True
    Left = 176
    Top = 208
    Data = {
      910000009619E0BD010000001800000004000000000003000000910002494404
      0001000200010007535542545950450200490008004175746F696E6300075265
      664B6F7066040001000000000009416E616C7973654E7204000100000000000A
      416E616C79736542657A01004900000001000557494454480200020032000100
      0C4155544F494E4356414C55450400010001000000}
    object dsWDID: TAutoIncField
      FieldName = 'ID'
    end
    object dsWDRefKopf: TIntegerField
      FieldName = 'RefKopf'
    end
    object dsWDAnalyseNr: TIntegerField
      FieldName = 'AnalyseNr'
    end
    object dsWDAnalseBez: TStringField
      FieldName = 'AnalyseBez'
      Size = 50
    end
  end
  object srcWD: TDataSource
    DataSet = dsWD
    Left = 248
    Top = 208
  end
  object repWD_Data: TfrxDBDataset
    UserName = 'WD_Data'
    CloseDataSource = False
    OpenDataSource = False
    DataSet = dsWD
    BCDToCurrency = False
    Left = 104
    Top = 208
  end
  object udsSummenData: TfrxUserDataSet
    RangeEnd = reCount
    RangeEndCount = 1
    UserName = 'SummenData'
    Fields.Strings = (
      'Summen')
    OnGetValue = udsSummenDataGetValue
    Left = 80
    Top = 328
  end
  object gtPDFDocument1: TgtPDFDocument
    About = 'Gnostice PDFtoolkit (www.gnostice.com)'
    Version = '5.0.0.726'
    OpenAfterSave = False
    MergeOptions = []
    EMailAfterSave = False
    ShowSetupDialog = False
    Left = 304
    Top = 312
  end
end
