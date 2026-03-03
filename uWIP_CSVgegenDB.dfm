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
  OnCreate = FormCreate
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
    ExplicitLeft = -112
    ExplicitTop = 72
    object JvPanel3: TJvPanel
      Left = 0
      Top = 568
      Width = 1276
      Height = 81
      Align = alBottom
      BevelOuter = bvNone
      TabOrder = 0
      ExplicitTop = 571
    end
    object JvPanel4: TJvPanel
      Left = 0
      Top = 81
      Width = 1276
      Height = 328
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 1
      ExplicitTop = 0
      object JvStringGrid1: TJvStringGrid
        Tag = 3
        AlignWithMargins = True
        Left = 3
        Top = 3
        Width = 1270
        Height = 322
        Align = alClient
        ColCount = 3
        FixedCols = 0
        RowCount = 201
        TabOrder = 0
        Alignment = taLeftJustify
        FixedFont.Charset = DEFAULT_CHARSET
        FixedFont.Color = clWindowText
        FixedFont.Height = -12
        FixedFont.Name = 'Segoe UI'
        FixedFont.Style = []
        ColWidths = (
          64
          64
          64)
        ColAligments = (
          0
          1
          1)
      end
    end
    object JvPanel5: TJvPanel
      Left = 0
      Top = 409
      Width = 1276
      Height = 159
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 2
      ExplicitTop = 568
      ExplicitHeight = 81
      object JvSplitter1: TJvSplitter
        Left = 0
        Top = 0
        Width = 1276
        Height = 5
        Cursor = crVSplit
        Align = alTop
      end
    end
    object JvPanel2: TJvPanel
      Left = 0
      Top = 0
      Width = 1276
      Height = 81
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 3
      ExplicitLeft = -24
      ExplicitTop = -24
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
    Left = 452
    Top = 189
    object LinkGridToDataSourceAdapterBindSource2: TLinkGridToDataSource
      Category = 'Schnelle Bindungen'
      DataSource = AdapterBindSource2
      GridControl = JvStringGrid1
      Columns = <
        item
          MemberName = 'AnalyseName'
        end
        item
          MemberName = 'AnalyseNr'
        end
        item
          MemberName = 'Endpreis'
        end>
    end
  end
end
