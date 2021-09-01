object FehlerMemData: TFehlerMemData
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  Height = 269
  Width = 327
  object mtFehler: TClientDataSet
    Aggregates = <>
    Params = <>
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
  end
end
