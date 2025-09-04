object RepPruefberichtForm: TRepPruefberichtForm
  Left = 0
  Top = 0
  Caption = 'RepPruefberichtForm'
  ClientHeight = 309
  ClientWidth = 598
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  TextHeight = 13
  object frxReport1: TfrxReport
    Version = '2023.3.4'
    DotMatrixReport = False
    IniFile = '\Software\Fast Reports'
    PreviewOptions.Buttons = [pbPrint, pbLoad, pbSave, pbExport, pbZoom, pbFind, pbOutline, pbPageSetup, pbTools, pbEdit, pbNavigator, pbExportQuick]
    PreviewOptions.Zoom = 1.000000000000000000
    PrintOptions.Printer = 'Default'
    PrintOptions.PrintOnSheet = 0
    PrintOptions.ShowDialog = False
    ReportOptions.CreateDate = 44207.616008819440000000
    ReportOptions.LastChange = 44207.676560925930000000
    ScriptLanguage = 'PascalScript'
    ScriptText.Strings = (
      'begin'
      ''
      'end.')
    Left = 56
    Top = 24
    Datasets = <
      item
        DataSet = dsPageHeader
        DataSetName = 'dsPageHeader'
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
      MirrorMargins = True
      DataSet = dsPageHeader
      DataSetName = 'dsPageHeader'
      Frame.Typ = []
      MirrorMode = []
      object PageHeader1: TfrxPageHeader
        FillType = ftBrush
        FillGap.Top = 0
        FillGap.Left = 0
        FillGap.Bottom = 0
        FillGap.Right = 0
        Frame.Typ = []
        Height = 71.811070000000000000
        Top = 18.897650000000000000
        Width = 718.110700000000000000
        object Picture1: TfrxPictureView
          AllowVectorExport = True
          Left = 11.338590000000000000
          Top = 7.559059999999999000
          Width = 120.944960000000000000
          Height = 37.795300000000000000
          Center = True
          DataField = 'Logo'
          DataSet = dsPageHeader
          DataSetName = 'dsPageHeader'
          Frame.Typ = []
          HightQuality = False
          Transparent = False
          TransparentColor = clWhite
        end
        object dsHeaderName: TfrxMemoView
          AllowVectorExport = True
          Left = 11.338590000000000000
          Top = 49.133890000000010000
          Width = 400.630180000000000000
          Height = 18.897650000000000000
          DataField = 'Name'
          DataSet = dsPageHeader
          DataSetName = 'dsPageHeader'
          Frame.Typ = []
          Memo.UTF8W = (
            '[dsPageHeader."Name"]')
        end
        object dsHeaderDatum: TfrxMemoView
          AllowVectorExport = True
          Left = 467.527830000000000000
          Top = 49.133890000000010000
          Width = 117.165430000000000000
          Height = 18.897650000000000000
          DataField = 'Datum'
          DataSet = dsPageHeader
          DataSetName = 'dsPageHeader'
          Frame.Typ = []
          Memo.UTF8W = (
            '[dsPageHeader."Datum"]')
        end
      end
    end
  end
  object dsPageHeader: TfrxDBDataset
    UserName = 'dsPageHeader'
    CloseDataSource = False
    FieldAliases.Strings = (
      'Logo=Logo'
      'Name=Name'
      'Datum=Datum')
    DataSet = qrPageHeader
    BCDToCurrency = False
    DataSetOptions = []
    Left = 152
    Top = 24
  end
  object qrPageHeader: TADOQuery
    ConnectionString = 
      'Provider=SQLOLEDB.1;Password=Winter2015!;Persist Security Info=T' +
      'rue;User ID=ladis;Initial Catalog=Test_Ladis;Data Source=EDEUBRE' +
      'APP003\SQLBRE03;Use Procedure for Prepare=1;Auto Translate=True;' +
      'Packet Size=4096;Workstation ID=ESEBREPC041;Use Encryption for D' +
      'ata=False;Tag with column collation when possible=False'
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      'select L.Daten as Logo'
      '    FROM Logo L'
      #9'where L.Gruppe =  '#39'Kopf'#39
      #9'  and L.GueltigAb = (select Max(m.GueltigAb)'
      #9'                       from Logo m'
      #9'                      where m.Gruppe = l.Gruppe'
      '              '#9#9#9#9'    and m.GueltigAb < GETDATE())'
      '')
    Left = 240
    Top = 24
    object qrPageHeaderLogo: TBlobField
      FieldName = 'Logo'
    end
    object qrPageHeaderName: TStringField
      FieldKind = fkCalculated
      FieldName = 'Name'
      Size = 50
      Calculated = True
    end
    object qrPageHeaderDatum: TStringField
      FieldKind = fkCalculated
      FieldName = 'Datum'
      Size = 10
      Calculated = True
    end
  end
end
