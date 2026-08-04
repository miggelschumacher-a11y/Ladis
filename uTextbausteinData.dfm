object TextbausteinData: TTextbausteinData
  OldCreateOrder = False
  Height = 369
  Width = 508
  object mtKundeTxt: TJvMemoryData
    FieldDefs = <>
    Left = 63
    Top = 128
    object mtKundeTxtRefKundeBez: TIntegerField
      FieldName = 'RefKundeBez'
      Visible = False
    end
    object mtKundeTxtTxtDE: TMemoField
      FieldName = 'TxtDE'
      BlobType = ftMemo
    end
    object mtKundeTxtTxtEN: TMemoField
      FieldName = 'TxtEN'
      BlobType = ftMemo
    end
  end
  object JvMemoryData2: TJvMemoryData
    FieldDefs = <>
    Left = 424
    Top = 248
  end
  object JvMemoryData3: TJvMemoryData
    FieldDefs = <>
    Left = 216
    Top = 280
  end
  object JvMemoryData4: TJvMemoryData
    FieldDefs = <>
    Left = 56
    Top = 232
  end
  object JvMemoryData5: TJvMemoryData
    FieldDefs = <>
    Left = 56
    Top = 304
  end
  object mtKunde: TJvMemoryData
    FieldDefs = <
      item
        Name = 'ID'
        DataType = ftInteger
      end
      item
        Name = 'Txt'
        DataType = ftMemo
      end>
    Left = 62
    Top = 25
    object mtKundeID: TIntegerField
      FieldName = 'ID'
    end
    object mtKundeKundeNr: TIntegerField
      FieldName = 'KundeNr'
    end
    object mtKundeFirma: TStringField
      FieldName = 'Firma'
      Size = 40
    end
  end
  object mtKundeBez: TJvMemoryData
    FieldDefs = <>
    Left = 62
    Top = 79
    object mtKundeBezKundeNr: TIntegerField
      FieldName = 'KundeNr'
      Visible = False
    end
    object mtKundeBezRefText: TIntegerField
      FieldName = 'RefText'
      Visible = False
    end
    object mtKundeBezBezeichnung: TStringField
      FieldName = 'Bezeichnung'
      Size = 30
    end
    object mtKundeBezID: TAutoIncField
      FieldName = 'ID'
      Visible = False
    end
  end
  object srcKunde: TJvDataSource
    Left = 136
    Top = 72
  end
  object JvDataSource2: TJvDataSource
    Left = 136
    Top = 128
  end
end
