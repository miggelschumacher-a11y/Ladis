object WIP_CSVgegenDB_Form: TWIP_CSVgegenDB_Form
  Left = 0
  Top = 0
  Caption = 'WIP_CSVgegenDB_Form'
  ClientHeight = 649
  ClientWidth = 1276
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poDesktopCenter
  OnClose = FormClose
  OnDestroy = FormDestroy
  TextHeight = 15
  object JvPanel1: TJvPanel
    Left = 0
    Top = 0
    Width = 1276
    Height = 649
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object JvSplitter1: TJvSplitter
      Left = 0
      Top = 409
      Width = 1276
      Height = 5
      Cursor = crVSplit
      Align = alTop
      ExplicitLeft = -3
      ExplicitTop = 403
    end
    object JvPanel3: TJvPanel
      Left = 0
      Top = 568
      Width = 1276
      Height = 81
      Align = alBottom
      BevelOuter = bvNone
      TabOrder = 0
    end
    object JvPanel4: TJvPanel
      Left = 0
      Top = 81
      Width = 1276
      Height = 328
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 1
      object lbDateiCSV: TLabel
        Left = 0
        Top = 0
        Width = 1276
        Height = 15
        Align = alTop
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
        ExplicitWidth = 3
      end
      object grdCSV: TJvStringGrid
        Tag = 26
        AlignWithMargins = True
        Left = 3
        Top = 18
        Width = 1270
        Height = 263
        Align = alClient
        ColCount = 26
        DefaultColWidth = 70
        FixedCols = 0
        RowCount = 201
        Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRowSelect, goFixedRowDefAlign]
        TabOrder = 0
        OnDrawCell = grdCSVDrawCell
        Alignment = taRightJustify
        FixedFont.Charset = DEFAULT_CHARSET
        FixedFont.Color = clWindowText
        FixedFont.Height = -12
        FixedFont.Name = 'Segoe UI'
        FixedFont.Style = []
        OnVerticalScroll = JvStringGrid1VerticalScroll
        OnHorizontalScroll = JvStringGrid1VerticalScroll
        ExplicitTop = 3
        ExplicitHeight = 278
        ColWidths = (
          68
          68
          68
          75
          75
          68
          150
          68
          175
          68
          68
          68
          68
          68
          68
          68
          68
          68
          68
          68
          68
          68
          68
          68
          68
          68)
        ColAligments = (
          0
          0
          1
          0
          0
          0
          0
          1
          0
          1
          0
          1
          0
          0
          0
          0
          0
          0
          0
          0
          0
          0
          0
          0
          0
          0)
      end
      object NavigatorBindSourceDB1: TBindNavigator
        Left = 0
        Top = 303
        Width = 1276
        Height = 25
        DataSource = AdapterBindSource2
        VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast]
        Align = alBottom
        Orientation = orHorizontal
        TabOrder = 1
        ExplicitTop = 279
      end
      object statusCSV: TJvStatusBar
        Left = 0
        Top = 284
        Width = 1276
        Height = 19
        Panels = <
          item
            Width = 50
          end>
        ExplicitLeft = 3
        ExplicitTop = 269
      end
    end
    object JvPanel5: TJvPanel
      Left = 0
      Top = 414
      Width = 1276
      Height = 154
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 2
      ExplicitLeft = 368
      ExplicitTop = 537
      ExplicitHeight = 159
    end
    object JvPanel2: TJvPanel
      Left = 0
      Top = 0
      Width = 1276
      Height = 81
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 3
    end
  end
  object DataGeneratorAdapter1: TDataGeneratorAdapter
    FieldDefs = <
      item
        Name = 'AnalyseName'
        Generator = 'LoremIpsum'
      end
      item
        Name = 'AnalyseNr'
        FieldType = ftInteger
        Generator = 'Integers'
      end
      item
        Name = 'Endpreis'
        FieldType = ftSingle
        Generator = 'Floats'
      end>
    Active = True
    AutoEdit = False
    AutoPost = False
    Options = [loptAllowInsert, loptAllowDelete, loptAllowModify]
    Left = 584
    Top = 209
  end
  object AdapterBindSource2: TAdapterBindSource
    AutoActivate = True
    OnCreateAdapter = AdapterBindSource2CreateAdapter
    Adapter = DataGeneratorAdapter1
    ScopeMappings = <>
    Left = 584
    Top = 264
  end
  object BindingsList1: TBindingsList
    Methods = <>
    OutputConverters = <>
    Left = 596
    Top = 341
    object LinkGridToDataSourceAdapterBindSource2: TLinkGridToDataSource
      Category = 'Schnelle Bindungen'
      DataSource = AdapterBindSource2
      GridControl = grdCSV
      Columns = <
        item
          MemberName = 'PI_Nr'
          ReadOnly = True
          Header = 'PI-Nr'
        end
        item
          MemberName = 'PB_Nr'
          ReadOnly = True
          Header = 'PB-Nr'
        end
        item
          MemberName = 'Pa_Nr'
          ReadOnly = True
          Header = 'PA-Nr'
          Alignment = taRightJustify
        end
        item
          MemberName = 'PA_Dat'
          ReadOnly = True
          Header = 'PA-Datum'
          Width = 75
        end
        item
          MemberName = 'FaktuDat'
          ReadOnly = True
          Header = 'Faktu-Datum'
          Width = 75
        end
        item
          MemberName = 'KundeNr'
          ReadOnly = True
          Header = 'Kunde-Nr.'
        end
        item
          MemberName = 'KundeName'
          ReadOnly = True
          Width = 150
          Alignment = taLeftJustify
        end
        item
          MemberName = 'AnalyseNr'
          ReadOnly = True
          Header = 'Analyse-Nr.'
          Width = 68
          Alignment = taRightJustify
        end
        item
          MemberName = 'AnalyseName'
          ReadOnly = True
          Header = 'Analyse'
          Width = 175
        end
        item
          MemberName = 'VkPreis'
          ReadOnly = True
          Header = 'VK-Preis'
          Alignment = taRightJustify
        end
        item
          MemberName = 'Rabatt'
          ReadOnly = True
        end
        item
          MemberName = 'Endpreis'
          ReadOnly = True
          Alignment = taRightJustify
        end
        item
          MemberName = 'Konto'
          ReadOnly = True
        end
        item
          MemberName = 'Kost1'
          ReadOnly = True
        end
        item
          MemberName = 'Kost2'
          ReadOnly = True
        end
        item
          MemberName = 'Kost3'
          ReadOnly = True
        end
        item
          MemberName = 'Kost4'
          ReadOnly = True
        end
        item
          MemberName = 'Kost5'
          ReadOnly = True
        end
        item
          MemberName = 'Kostbetrag1'
          ReadOnly = True
          Width = 68
        end
        item
          MemberName = 'Kostbetrag2'
          ReadOnly = True
          Width = 68
        end
        item
          MemberName = 'Kostbetrag3'
          ReadOnly = True
          Width = 68
        end
        item
          MemberName = 'Kostbetrag4'
          ReadOnly = True
          Width = 68
        end
        item
          MemberName = 'Kostbetrag5'
          ReadOnly = True
          Width = 68
        end
        item
          MemberName = 'PaketNr'
          ReadOnly = True
          Header = 'Paket-Nr'
        end
        item
          MemberName = 'PB_Status'
          ReadOnly = True
          Header = 'PB-Status'
        end
        item
          MemberName = 'PA_Status'
          ReadOnly = True
          Header = 'PA-Status'
        end>
      DefaultColumnWidth = 68
    end
  end
end
