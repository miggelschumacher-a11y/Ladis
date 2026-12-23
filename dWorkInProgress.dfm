object WorkInProgressData: TWorkInProgressData
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 405
  Width = 711
  object Conn: TADOConnection
    LoginPrompt = False
    BeforeConnect = ConnBeforeConnect
    Left = 96
    Top = 48
  end
  object qrWIP: TADOQuery
    Connection = Conn
    Parameters = <>
    Left = 96
    Top = 104
  end
  object prcIU_WIP: TADOStoredProc
    Connection = Conn
    ProcedureName = 'IU_WorkInProgress'
    Parameters = <>
    Left = 96
    Top = 160
  end
  object prcD_WIP: TADOStoredProc
    Connection = Conn
    ProcedureName = 'D_WorkInProgress'
    Parameters = <>
    Left = 96
    Top = 216
  end
  object prcEmptyWIP: TADOStoredProc
    Connection = Conn
    ProcedureName = 'EmptyWorkInProgress'
    Parameters = <>
    Left = 96
    Top = 272
  end
  object qrArchivedWIP: TADOQuery
    Connection = Conn
    Parameters = <>
    Left = 197
    Top = 104
  end
  object prcIU_ArchivedWIP: TADOStoredProc
    Connection = Conn
    ProcedureName = 'IU_ArchivedWIP'
    Parameters = <>
    Left = 197
    Top = 160
  end
  object prcD_ArchivedWIP: TADOStoredProc
    Connection = Conn
    ProcedureName = 'D_ArchivedWIP'
    Parameters = <>
    Left = 197
    Top = 216
  end
  object qrIsArchivEmpty: TADOQuery
    Connection = Conn
    Parameters = <>
    SQL.Strings = (
      'select top 1 ID from WorkInProgress_V')
    Left = 347
    Top = 99
  end
  object prcU_ArchivedWIP_FakturDatum: TADOStoredProc
    Connection = Conn
    ProcedureName = 'U_ArchivedWIP_FakturDatum'
    Parameters = <>
    Left = 350
    Top = 161
  end
  object prcU_WIP_FakturDatum: TADOStoredProc
    Connection = Conn
    ProcedureName = 'U_WIP_FakturDatum'
    Parameters = <>
    Left = 350
    Top = 217
  end
  object cdsWIP: TClientDataSet
    Aggregates = <>
    IndexFieldNames = 'PI'
    Params = <>
    Left = 528
    Top = 120
    object cdsWIPPI: TStringField
      FieldName = 'PI'
      Size = 10
    end
    object cdsWIPDatei: TStringField
      FieldName = 'Datei'
      Size = 250
    end
    object cdsWIPAnalysename: TStringField
      FieldName = 'Analysename'
      Size = 100
    end
    object cdsWIPAnalyseNr: TIntegerField
      FieldName = 'AnalyseNr'
    end
    object cdsWIPEndpreis: TFloatField
      FieldName = 'Endpreis'
      DisplayFormat = '0.00'
    end
    object cdsWIPFaktuDat: TDateTimeField
      FieldName = 'FaktuDat'
      OnGetText = cdsWIPPA_DatGetText
    end
    object cdsWIPKonto: TIntegerField
      FieldName = 'Konto'
    end
    object cdsWIPKost1: TIntegerField
      FieldName = 'Kost1'
    end
    object cdsWIPKost2: TIntegerField
      FieldName = 'Kost2'
    end
    object cdsWIPKost3: TIntegerField
      FieldName = 'Kost3'
    end
    object cdsWIPKost4: TIntegerField
      FieldName = 'Kost4'
    end
    object cdsWIPKost5: TIntegerField
      FieldName = 'Kost5'
    end
    object cdsWIPKostBetrag1: TFloatField
      FieldName = 'KostBetrag1'
      DisplayFormat = '0.00'
    end
    object cdsWIPKostBetrag2: TFloatField
      FieldName = 'KostBetrag2'
      DisplayFormat = '0.00'
    end
    object cdsWIPKostBetrag3: TFloatField
      FieldName = 'KostBetrag3'
      DisplayFormat = '0.00'
    end
    object cdsWIPKostBetrag4: TFloatField
      FieldName = 'KostBetrag4'
      DisplayFormat = '0.00'
    end
    object cdsWIPKostBetrag5: TFloatField
      FieldName = 'KostBetrag5'
      DisplayFormat = '0.00'
    end
    object cdsWIPKundeNr: TIntegerField
      FieldName = 'KundeNr'
    end
    object cdsWIPPaketNr: TIntegerField
      FieldName = 'PaketNr'
    end
    object cdsWIPPA_Dat: TDateTimeField
      FieldName = 'PA_Dat'
      OnGetText = cdsWIPPA_DatGetText
    end
    object cdsWIPPA_Status: TStringField
      FieldName = 'PA_Status'
    end
    object cdsWIPPB_Nr: TStringField
      FieldName = 'PB_Nr'
      Size = 11
    end
    object cdsWIPPB_Status: TStringField
      FieldName = 'PB_Status'
    end
    object cdsWIPRabatt: TFloatField
      FieldName = 'Rabatt'
      DisplayFormat = '0.00'
    end
    object cdsWIPPA_Nr: TIntegerField
      FieldName = 'PA_Nr'
    end
    object cdsWIPVkPreis: TFloatField
      FieldName = 'VkPreis'
      DisplayFormat = '0.00'
    end
    object cdsWIPKundeName: TStringField
      FieldName = 'KundeName'
      Size = 50
    end
    object cdsWIPText: TMemoField
      FieldName = 'Text'
      BlobType = ftMemo
    end
  end
  object prcUebernahmeWorkInProgressBackup: TADOStoredProc
    Connection = Conn
    ProcedureName = 'usp_UebernahmeWorkInProgressBackup'
    Parameters = <>
    Left = 350
    Top = 305
  end
  object qrSageTest: TADOQuery
    Connection = Conn
    Parameters = <>
    SQL.Strings = (
      'select top 1 SageTest from Konfig')
    Left = 523
    Top = 187
  end
  object qrBelegExists: TADOQuery
    Connection = Conn
    Parameters = <
      item
        Name = 'PA'
        Size = -1
        Value = Null
      end>
    SQL.Strings = (
      '  select distinct BelegNummer, BelegArt'
      'from SageBeleg'
      'where PA_Calc = :PA'
      
        'and belegart in ('#39'Sammelrechnung'#39','#39'Sofortrechnung'#39','#39'Rechnung'#39','#39'L' +
        'ieferschein'#39');')
    Left = 523
    Top = 243
  end
end
