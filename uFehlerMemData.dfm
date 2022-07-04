object FehlerMemData: TFehlerMemData
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  Height = 269
  Width = 327
  object mtFehler: TClientDataSet
    Aggregates = <>
    FieldDefs = <
      item
        Name = 'ID'
        Attributes = [faReadonly]
        DataType = ftAutoInc
      end
      item
        Name = 'PI'
        DataType = ftLargeint
      end
      item
        Name = 'PB'
        DataType = ftString
        Size = 12
      end
      item
        Name = 'AnalyseNr'
        DataType = ftInteger
      end
      item
        Name = 'AnalyseBez'
        DataType = ftString
        Size = 100
      end
      item
        Name = 'KundeNr'
        DataType = ftInteger
      end
      item
        Name = 'KundeName'
        DataType = ftString
        Size = 100
      end
      item
        Name = 'FehlerText'
        DataType = ftMemo
        Size = 4000
      end
      item
        Name = 'DateinameLangePB_PDF'
        DataType = ftString
        Size = 200
      end
      item
        Name = 'Ok'
        DataType = ftSmallint
      end
      item
        Name = 'DB_ID'
        DataType = ftInteger
      end
      item
        Name = 'Ulfd'
        DataType = ftSmallint
      end
      item
        Name = 'FehlerTyp'
        DataType = ftSmallint
      end>
    IndexDefs = <>
    Params = <>
    StoreDefs = True
    OnCalcFields = mtFehlerCalcFields
    Left = 72
    Top = 32
    object mtFehlerID: TAutoIncField
      FieldName = 'ID'
      Visible = False
    end
    object mtFehlerPI: TLargeintField
      FieldName = 'PI'
    end
    object mtFehlerPB: TStringField
      FieldName = 'PB'
      Size = 12
    end
    object mtFehlerAnalyseNr: TIntegerField
      FieldName = 'AnalyseNr'
    end
    object mtFehlerAnalyseBez: TStringField
      FieldName = 'AnalyseBez'
      Size = 100
    end
    object mtFehlerKundeNr: TIntegerField
      FieldName = 'KundeNr'
    end
    object mtFehlerKundeName: TStringField
      FieldName = 'KundeName'
      Size = 100
    end
    object mtFehlerFehlerText: TMemoField
      FieldName = 'FehlerText'
      BlobType = ftMemo
      Size = 4000
    end
    object mtFehlerDateinameLangePB_PDF: TStringField
      FieldName = 'DateinameLangePB_PDF'
      Size = 200
    end
    object mtFehlerNurDateinamePB_PDF: TStringField
      FieldKind = fkCalculated
      FieldName = 'NurDateinamePB_PDF'
      Size = 100
      Calculated = True
    end
    object mtFehlerOk: TSmallintField
      FieldName = 'Ok'
      OnGetText = mtFehlerOkGetText
    end
    object mtFehlerDB_ID: TIntegerField
      FieldName = 'DB_ID'
    end
    object mtFehlerUlfd: TSmallintField
      FieldName = 'Ulfd'
    end
    object mtFehlerFehlerTyp: TSmallintField
      FieldName = 'FehlerTyp'
    end
  end
end
