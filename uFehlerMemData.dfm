object FehlerMemData: TFehlerMemData
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  Height = 269
  Width = 327
  object mtFehler: TClientDataSet
    Active = True
    Aggregates = <>
    Params = <>
    OnCalcFields = mtFehlerCalcFields
    Left = 72
    Top = 32
    Data = {
      520100009619E0BD01000000180000000C000000000003000000520102494404
      0001000000010007535542545950450200490008004175746F696E6300025049
      08000100000000000250420100490000000100055749445448020002000C0009
      416E616C7973654E7204000100000000000A416E616C79736542657A01004900
      00000100055749445448020002006400074B756E64654E720400010000000000
      094B756E64654E616D6501004900000001000557494454480200020064000A46
      65686C65725465787404004B0000000200075355425459504502004900050054
      6578740005574944544802000200A00F1444617465696E616D654C616E676550
      425F504446010049000000010005574944544802000200C800024F6B02000100
      000000000544425F4944040001000000000004556C6664020001000000000001
      000C4155544F494E4356414C55450400010001000000}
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
  end
end
