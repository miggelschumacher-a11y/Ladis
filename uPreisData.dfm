object PreisData: TPreisData
  OldCreateOrder = False
  Height = 372
  Width = 447
  object mtAnalysePreis: TJvMemoryData
    FieldDefs = <>
    KeyFieldNames = 'AnalyseBez'
    OnNewRecord = mtAnalysePreisNewRecord
    Left = 64
    Top = 40
    object mtAnalysePreisAnalyseNr: TIntegerField
      FieldName = 'AnalyseNr'
    end
    object mtAnalysePreisAnalyseBez: TStringField
      FieldName = 'AnalyseBez'
      Size = 40
    end
    object mtAnalysePreisVkPreis: TFloatField
      FieldName = 'VkPreis'
      DisplayFormat = '0.00'
    end
    object mtAnalysePreisSonderpreis: TFloatField
      FieldName = 'Sonderpreis'
      DisplayFormat = '0.00'
    end
    object mtAnalysePreisPreisKat2: TFloatField
      FieldName = 'PreisKat2'
      DisplayFormat = '0.00'
    end
    object mtAnalysePreisNeuVkPreis: TFloatField
      FieldName = 'NeuVkPreis'
      DisplayFormat = '0.00'
    end
    object mtAnalysePreisNeuSonderPreis: TFloatField
      FieldName = 'NeuSonderPreis'
      DisplayFormat = '0.00'
    end
    object mtAnalysePreisNeuPreisKat2: TFloatField
      FieldName = 'NeuPreisKat2'
      DisplayFormat = '0.00'
    end
    object mtAnalysePreisAktivPreisKat2: TBooleanField
      FieldName = 'AktivPreisKat2'
    end
    object mtAnalysePreisAktivSonderPreis: TBooleanField
      FieldName = 'AktivSonderPreis'
    end
    object mtAnalysePreisAktivVkPreis: TBooleanField
      FieldName = 'AktivVkPreis'
    end
    object mtAnalysePreisPreisKat3: TFloatField
      FieldName = 'PreisKat4'
      DisplayFormat = '0.00'
    end
    object mtAnalysePreisNeuPreisKat3: TFloatField
      FieldName = 'NeuPreisKat4'
      DisplayFormat = '0.00'
    end
    object mtAnalysePreisAktivPreisKat4: TBooleanField
      FieldName = 'AktivPreisKat4'
    end
  end
  object mtPaketPreis: TJvMemoryData
    FieldDefs = <>
    OnNewRecord = mtAnalysePreisNewRecord
    Left = 176
    Top = 40
    object mtPaketPreisPaketNr: TIntegerField
      FieldName = 'PaketNr'
    end
    object mtPaketPreisVkPreis: TFloatField
      FieldName = 'VkPreis'
      DisplayFormat = '0.00'
    end
    object mtPaketPreisSonderPreis: TFloatField
      FieldName = 'SonderPreis'
      DisplayFormat = '0.00'
    end
    object mtPaketPreisPreisKat2: TFloatField
      FieldName = 'PreisKat2'
      DisplayFormat = '0.00'
    end
    object mtPaketPreisNeusonderPreis: TFloatField
      FieldName = 'NeusonderPreis'
      DisplayFormat = '0.00'
    end
    object mtPaketPreisNeuPreisKat2: TFloatField
      FieldName = 'NeuPreisKat2'
      DisplayFormat = '0.00'
    end
    object mtPaketPreisAktivPreisKat2: TBooleanField
      FieldName = 'AktivPreisKat2'
    end
    object mtPaketPreisAktivSonderPreis: TBooleanField
      FieldName = 'AktivSonderPreis'
    end
    object mtPaketPreisAktivVkPreis: TBooleanField
      FieldName = 'AktivVkPreis'
    end
    object mtPaketPreisPaketBez: TStringField
      FieldName = 'PaketBez'
      Size = 40
    end
    object mtPaketPreisNeuVkPreis: TFloatField
      FieldName = 'NeuVkPreis'
      DisplayFormat = '0.00'
    end
    object mtPaketPreisPreisKat3: TFloatField
      FieldName = 'PreisKat4'
      DisplayFormat = '0.00'
    end
    object mtPaketPreisNeuPreisKat3: TFloatField
      FieldName = 'NeuPreisKat4'
      DisplayFormat = '0.00'
    end
    object mtPaketPreisAktivPreisKat4: TBooleanField
      FieldName = 'AktivPreisKat4'
    end
  end
  object mtFixParaPreis: TJvMemoryData
    FieldDefs = <>
    OnNewRecord = mtFixParaPreisNewRecord
    Left = 296
    Top = 40
    object mtFixParaPreisListenNr: TIntegerField
      FieldName = 'ListenNr'
    end
    object mtFixParaPreisParaFixBez: TStringField
      FieldName = 'ParaFixBez'
      Size = 40
    end
    object mtFixParaPreisVkPreis: TFloatField
      FieldName = 'VkPreis'
      DisplayFormat = '0.00'
    end
    object mtFixParaPreisParaFixGruppe: TStringField
      FieldName = 'ParaFixGruppe'
      Size = 40
    end
    object mtFixParaPreisAktivVkPreis: TBooleanField
      FieldName = 'AktivVkPreis'
    end
    object mtFixParaPreisNeuVkPreis: TFloatField
      FieldName = 'NeuVkPreis'
      DisplayFormat = '0.00'
    end
    object mtFixParaPreisSatzNr: TIntegerField
      FieldName = 'SatzNr'
    end
    object mtFixParaPreisVkPreis2: TFloatField
      FieldName = 'VkPreis2'
      DisplayFormat = '0.00'
    end
    object mtFixParaPreisNeuVkPreis2: TFloatField
      FieldName = 'NeuVkPreis2'
      DisplayFormat = '0.00'
    end
    object mtFixParaPreisAktivVkPreis2: TBooleanField
      FieldName = 'AktivVkPreis2'
    end
  end
end
