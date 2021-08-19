object LarborArbeitsListeForm: TLarborArbeitsListeForm
  Left = 0
  Top = 0
  Caption = 'Larbor-Arbeits-Liste'
  ClientHeight = 554
  ClientWidth = 940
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
  object PageControl1: TPageControl
    AlignWithMargins = True
    Left = 10
    Top = 43
    Width = 920
    Height = 501
    Margins.Left = 10
    Margins.Top = 5
    Margins.Right = 10
    Margins.Bottom = 10
    ActivePage = TabSheet2
    Align = alClient
    TabOrder = 0
    OnChange = PageControl1Change
    object TabSheet1: TTabSheet
      Caption = 'Generieren'
      ExplicitLeft = 0
      ExplicitTop = 0
      ExplicitWidth = 0
      ExplicitHeight = 0
      object Panel1: TPanel
        AlignWithMargins = True
        Left = 10
        Top = 10
        Width = 892
        Height = 453
        Margins.Left = 10
        Margins.Top = 10
        Margins.Right = 10
        Margins.Bottom = 10
        Align = alClient
        BevelOuter = bvNone
        TabOrder = 0
        object Panel3: TPanel
          Left = 0
          Top = 0
          Width = 892
          Height = 453
          Margins.Left = 10
          Margins.Top = 10
          Margins.Right = 10
          Margins.Bottom = 10
          Align = alClient
          BevelOuter = bvNone
          TabOrder = 0
          object grdList: TDBGrid
            Left = 0
            Top = 38
            Width = 892
            Height = 390
            Align = alClient
            DataSource = srcListe
            TabOrder = 0
            TitleFont.Charset = DEFAULT_CHARSET
            TitleFont.Color = clWindowText
            TitleFont.Height = -11
            TitleFont.Name = 'Tahoma'
            TitleFont.Style = []
          end
          object DBNavigator2: TDBNavigator
            Left = 0
            Top = 428
            Width = 892
            Height = 25
            DataSource = srcListe
            VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast]
            Align = alBottom
            Kind = dbnHorizontal
            TabOrder = 1
          end
          object Panel2: TPanel
            Left = 0
            Top = 0
            Width = 892
            Height = 38
            Align = alTop
            BevelOuter = bvNone
            TabOrder = 2
            object chkSalmonella: TCheckBox
              Left = 0
              Top = 8
              Width = 97
              Height = 17
              Caption = 'Salmonella'
              TabOrder = 0
            end
            object chkListeriaMonocytogenes: TCheckBox
              Left = 238
              Top = 8
              Width = 129
              Height = 17
              Caption = 'ListeriaMonocytogenes'
              TabOrder = 1
            end
            object chkEHEC: TCheckBox
              Left = 187
              Top = 8
              Width = 47
              Height = 17
              Caption = 'EHEC'
              TabOrder = 2
            end
            object chkClostridiumPerfringens: TCheckBox
              Left = 78
              Top = 8
              Width = 97
              Height = 17
              Caption = 'ClostridiumPerfringens'
              TabOrder = 3
            end
            object btnListeGenerieren: TButton
              Left = 527
              Top = 3
              Width = 89
              Height = 25
              Caption = 'Liste generieren'
              TabOrder = 4
              OnClick = btnListeGenerierenClick
            end
            object chkListeria24H: TCheckBox
              Left = 373
              Top = 8
              Width = 74
              Height = 17
              Caption = 'Listeria24H'
              TabOrder = 5
            end
            object chkListeriaSpp: TCheckBox
              Left = 450
              Top = 8
              Width = 74
              Height = 17
              Caption = 'ListeriaSpp'
              TabOrder = 6
            end
          end
        end
      end
    end
    object tabDrucken: TTabSheet
      Caption = 'Vorschau'
      ImageIndex = 1
      object frxPreview1: TfrxPreview
        AlignWithMargins = True
        Left = 3
        Top = 3
        Width = 906
        Height = 467
        Align = alClient
        OutlineVisible = False
        OutlineWidth = 120
        ThumbnailVisible = False
        UseReportHints = True
      end
    end
    object tbDruck: TTabSheet
      Caption = 'Zuletzt gedruckt'
      ImageIndex = 2
      ExplicitLeft = 0
      ExplicitTop = 0
      ExplicitWidth = 0
      ExplicitHeight = 0
      object DBGrid1: TDBGrid
        Left = 0
        Top = 0
        Width = 912
        Height = 473
        Align = alClient
        DataSource = srcLastDate
        Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgConfirmDelete, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
        TabOrder = 0
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -11
        TitleFont.Name = 'Tahoma'
        TitleFont.Style = []
      end
    end
    object TabSheet2: TTabSheet
      Caption = 'Parameterlisten'
      ImageIndex = 3
      ExplicitLeft = 0
      ExplicitTop = 0
      ExplicitWidth = 0
      ExplicitHeight = 0
      object Panel4: TPanel
        AlignWithMargins = True
        Left = 3
        Top = 3
        Width = 906
        Height = 467
        Align = alClient
        BevelOuter = bvNone
        TabOrder = 0
        object grdParaList: TDBGrid
          Left = 0
          Top = 0
          Width = 906
          Height = 442
          Align = alClient
          DataSource = srcParaListe
          TabOrder = 0
          TitleFont.Charset = DEFAULT_CHARSET
          TitleFont.Color = clWindowText
          TitleFont.Height = -11
          TitleFont.Name = 'Tahoma'
          TitleFont.Style = []
        end
        object DBNavigator1: TDBNavigator
          Left = 0
          Top = 442
          Width = 906
          Height = 25
          DataSource = srcParaListe
          Align = alBottom
          Kind = dbnHorizontal
          TabOrder = 1
        end
      end
    end
  end
  object Panel5: TPanel
    AlignWithMargins = True
    Left = 10
    Top = 10
    Width = 920
    Height = 28
    Margins.Left = 10
    Margins.Top = 10
    Margins.Right = 10
    Margins.Bottom = 0
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 1
    object btnDrucken: TButton
      Left = 0
      Top = 2
      Width = 75
      Height = 25
      Caption = 'Drucken'
      TabOrder = 0
      OnClick = btnDruckenClick
    end
  end
  object srcListe: TDataSource
    Left = 640
    Top = 136
  end
  object Report: TfrxReport
    Version = '4.12.2'
    DotMatrixReport = False
    IniFile = '\Software\Fast Reports'
    Preview = frxPreview1
    PreviewOptions.Buttons = [pbPrint, pbLoad, pbSave, pbExport, pbZoom, pbFind, pbOutline, pbPageSetup, pbTools, pbEdit, pbNavigator, pbExportQuick]
    PreviewOptions.Zoom = 1.000000000000000000
    PrintOptions.Printer = 'Default'
    PrintOptions.PrintOnSheet = 0
    ReportOptions.CreateDate = 43126.513027025460000000
    ReportOptions.LastChange = 43143.472420717590000000
    ScriptLanguage = 'PascalScript'
    ScriptText.Strings = (
      'begin'
      ''
      'end.')
    OnAfterPrintReport = ReportAfterPrintReport
    Left = 728
    Top = 64
    Datasets = <
      item
        DataSet = frxDBDataset1
        DataSetName = 'dsListe'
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
      object DetailData1: TfrxDetailData
        Height = 37.795275590000000000
        Top = 188.976500000000000000
        Width = 718.110700000000000000
        DataSet = frxDBDataset1
        DataSetName = 'dsListe'
        KeepHeader = True
        RowCount = 0
        object Shape1: TfrxShapeView
          Align = baClient
          Width = 718.110700000000000000
          Height = 37.795275590000000000
          ShowHint = False
        end
        object dsListeNrInGruppe: TfrxMemoView
          Left = 3.779530000000000000
          Width = 37.795275590000000000
          Height = 18.897650000000000000
          ShowHint = False
          DataField = 'NrInGruppe'
          DataSet = frxDBDataset1
          DataSetName = 'dsListe'
          Memo.UTF8W = (
            '[dsListe."NrInGruppe"]')
        end
        object dsListePI: TfrxMemoView
          Left = 45.133890000000000000
          Width = 83.149611180000000000
          Height = 18.897650000000000000
          ShowHint = False
          DataField = 'PI'
          DataSet = frxDBDataset1
          DataSetName = 'dsListe'
          Memo.UTF8W = (
            '[dsListe."PI"]')
        end
        object Memo1: TfrxMemoView
          Left = 132.504020000000000000
          Width = 75.590551180000000000
          Height = 18.897650000000000000
          ShowHint = False
          DataSet = frxDBDataset1
          DataSetName = 'dsListe'
          Memo.UTF8W = (
            '[dsListe."Ergebnis"]')
        end
        object Memo2: TfrxMemoView
          Left = 291.874150000000000000
          Width = 306.141807950000000000
          Height = 18.897650000000000000
          ShowHint = False
          DataSet = frxDBDataset1
          DataSetName = 'dsListe'
          Memo.UTF8W = (
            '[dsListe."KundenName"]')
        end
        object Memo4: TfrxMemoView
          Left = 604.724800000000000000
          Width = 113.385826770000000000
          Height = 18.897650000000000000
          ShowHint = False
          DataSet = frxDBDataset1
          DataSetName = 'dsListe'
          Memo.UTF8W = (
            '[dsListe."Termin"]')
        end
        object Line1: TfrxLineView
          Left = 130.724490000000000000
          Top = 1.133858267716533000
          Height = 37.417322834645680000
          ShowHint = False
          Frame.Typ = [ftLeft]
        end
        object Line2: TfrxLineView
          Left = 43.574830000000080000
          Top = 1.133858267716533000
          Height = 37.417322834645680000
          ShowHint = False
          Frame.Typ = [ftLeft]
        end
        object Line3: TfrxLineView
          Left = 288.315090000000000000
          Top = 1.133858267716533000
          Height = 37.795275590000000000
          ShowHint = False
          Frame.Typ = [ftLeft]
        end
        object Line5: TfrxLineView
          Left = 602.945270000000000000
          Top = 1.000000000000000000
          Height = 37.417322830000010000
          ShowHint = False
          Frame.Typ = [ftLeft]
        end
      end
      object MasterData1: TfrxMasterData
        Top = 102.047310000000000000
        Visible = False
        Width = 718.110700000000000000
        DataSet = frxDBDataset1
        DataSetName = 'dsListe'
        RowCount = 0
      end
      object PageHeader1: TfrxPageHeader
        Height = 22.677180000000000000
        Top = 18.897650000000000000
        Width = 718.110700000000000000
        object Time: TfrxMemoView
          Left = 631.181510000000000000
          Width = 79.370130000000000000
          Height = 18.897650000000000000
          ShowHint = False
          Memo.UTF8W = (
            '[Time]')
        end
        object Date: TfrxMemoView
          Align = baRight
          Left = 563.149969999999900000
          Width = 68.031540000000040000
          Height = 18.897650000000000000
          ShowHint = False
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Memo.UTF8W = (
            '[Date]')
          ParentFont = False
        end
      end
      object GroupHeader1: TfrxGroupHeader
        Height = 41.574830000000000000
        Top = 124.724490000000000000
        Width = 718.110700000000000000
        Condition = 'dsListe."Gruppe"'
        KeepTogether = True
        ReprintOnNewPage = True
        ResetPageNumbers = True
        StartNewPage = True
        object Memo5: TfrxMemoView
          Left = 4.559059999999999000
          Top = 21.661409999999990000
          Width = 30.236240000000000000
          Height = 18.897650000000000000
          ShowHint = False
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Memo.UTF8W = (
            'Nr.')
          ParentFont = False
        end
        object Memo6: TfrxMemoView
          Left = 47.755907950000000000
          Top = 21.661409999999990000
          Width = 75.590551180000000000
          Height = 18.897650000000000000
          ShowHint = False
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Memo.UTF8W = (
            'PI')
          ParentFont = False
        end
        object Memo7: TfrxMemoView
          Left = 137.125986690000000000
          Top = 21.661409999999990000
          Width = 75.590551180000000000
          Height = 18.897650000000000000
          ShowHint = False
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Memo.UTF8W = (
            'Ergebnis')
          ParentFont = False
        end
        object Memo8: TfrxMemoView
          Left = 294.086665430000100000
          Top = 21.661409999999990000
          Width = 272.125984250000000000
          Height = 18.897650000000000000
          ShowHint = False
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Memo.UTF8W = (
            'Kunde')
          ParentFont = False
        end
        object Memo10: TfrxMemoView
          Left = 605.386210000000000000
          Top = 21.661409999999990000
          Width = 94.488250000000000000
          Height = 18.897650000000000000
          ShowHint = False
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Memo.UTF8W = (
            'Termin')
          ParentFont = False
        end
        object Memo3: TfrxMemoView
          Left = 3.779530000000000000
          Width = 113.385826770000000000
          Height = 18.897650000000000000
          ShowHint = False
          DataField = 'Gruppe'
          DataSet = frxDBDataset1
          DataSetName = 'dsListe'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -19
          Font.Name = 'Arial'
          Font.Style = [fsBold]
          Memo.UTF8W = (
            '[dsListe."Gruppe"]')
          ParentFont = False
        end
      end
    end
  end
  object frxDBDataset1: TfrxDBDataset
    UserName = 'dsListe'
    CloseDataSource = False
    OpenDataSource = False
    DataSet = LarborArbeitsListeData.cdListe
    BCDToCurrency = False
    Left = 824
    Top = 64
  end
  object srcLastDate: TDataSource
    Left = 568
    Top = 136
  end
  object srcParaListe: TDataSource
    OnDataChange = srcParaListeDataChange
    Left = 480
    Top = 136
  end
end
