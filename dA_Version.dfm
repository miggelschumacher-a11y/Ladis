object A_VersionData: TA_VersionData
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 332
  Width = 782
  object Conn: TADOConnection
    LoginPrompt = False
    BeforeConnect = ConnBeforeConnect
    Left = 104
    Top = 40
  end
  object qrA_VersionText: TADOQuery
    Connection = Conn
    Parameters = <>
    Left = 104
    Top = 112
  end
  object prcIU_A_VersionText: TADOStoredProc
    Connection = Conn
    ProcedureName = 'IU_A_VersionText'
    Parameters = <>
    Left = 104
    Top = 184
  end
  object qrA_VersionProbenAnalyse: TADOQuery
    Connection = Conn
    Parameters = <>
    Left = 256
    Top = 112
  end
  object prcIU_A_VersionProbenAnalyse: TADOStoredProc
    Connection = Conn
    ProcedureName = 'IU_A_Version'
    Parameters = <>
    Left = 256
    Top = 184
  end
  object prcD_A_VersionText: TADOStoredProc
    Connection = Conn
    ProcedureName = 'D_A_VersionText'
    Parameters = <>
    Left = 112
    Top = 248
  end
  object prcD_A_VersionProbenAnalyse: TADOStoredProc
    Connection = Conn
    ProcedureName = 'D_A_Version'
    Parameters = <>
    Left = 256
    Top = 248
  end
  object cdsA_VersionText: TClientDataSet
    Aggregates = <>
    FieldDefs = <>
    IndexDefs = <
      item
        Name = 'cdsA_VersionTextIndex1'
        Fields = 'Nummer'
        Options = [ixUnique]
      end>
    IndexName = 'cdsA_VersionTextIndex1'
    Params = <>
    ProviderName = 'dpA_VersionText'
    StoreDefs = True
    AfterInsert = cdsA_VersionTextAfterInsert
    AfterPost = cdsA_VersionTextAfterPost
    BeforeDelete = cdsA_VersionTextBeforeDelete
    OnNewRecord = cdsA_VersionTextNewRecord
    OnPostError = cdsA_VersionTextPostError
    Left = 528
    Top = 112
    object cdsA_VersionTextID: TIntegerField
      FieldName = 'ID'
    end
    object cdsA_VersionTextNummer: TIntegerField
      FieldName = 'Nummer'
      Required = True
      MaxValue = 99999
      MinValue = 1
    end
    object cdsA_VersionTextFK_Textbaustein: TIntegerField
      FieldName = 'FK_Textbaustein'
    end
    object cdsA_VersionTextKategorie: TStringField
      FieldName = 'Kategorie'
    end
    object cdsA_VersionTextInhaltDE: TWideStringField
      FieldName = 'InhaltDE'
      Size = 2000
    end
    object cdsA_VersionTextInhaltEN: TWideStringField
      FieldName = 'InhaltEN'
      Size = 2000
    end
    object cdsA_VersionTextAngelegtAm: TDateTimeField
      FieldName = 'AngelegtAm'
    end
    object cdsA_VersionTextAngelegtVon: TWideStringField
      FieldName = 'AngelegtVon'
      Size = 25
    end
  end
  object dpA_VersionText: TDataSetProvider
    DataSet = qrA_VersionText
    Left = 408
    Top = 112
  end
  object dpA_VersionProbenAnalyse: TDataSetProvider
    DataSet = qrA_VersionProbenAnalyse
    Left = 424
    Top = 186
  end
  object cdsA_VersionProbenAnalyse: TClientDataSet
    Aggregates = <>
    Params = <>
    ProviderName = 'dpA_VersionProbenAnalyse'
    AfterPost = cdsA_VersionProbenAnalyseAfterPost
    AfterCancel = cdsA_VersionProbenAnalyseAfterCancel
    OnNewRecord = cdsA_VersionTextNewRecord
    Left = 582
    Top = 186
    object cdsA_VersionProbenAnalysePI: TWideStringField
      FieldName = 'PI'
      Size = 10
    end
    object cdsA_VersionProbenAnalyseKorrekturNr: TByteField
      FieldName = 'KorrekturNr'
    end
    object cdsA_VersionProbenAnalyseUlfd: TByteField
      FieldName = 'Ulfd'
    end
    object cdsA_VersionProbenAnalyseAngelegtAm: TDateTimeField
      FieldName = 'AngelegtAm'
    end
    object cdsA_VersionProbenAnalyseAngelegtVon: TWideStringField
      FieldName = 'AngelegtVon'
      Size = 25
    end
    object cdsA_VersionProbenAnalyseNummer: TIntegerField
      FieldName = 'Nummer'
    end
    object cdsA_VersionProbenAnalyseInhaltDE: TWideStringField
      FieldName = 'InhaltDE'
      Size = 2000
    end
    object cdsA_VersionProbenAnalyseInhaltEN: TWideStringField
      FieldName = 'InhaltEN'
      Size = 2000
    end
    object cdsA_VersionProbenAnalyseFK_Textbaustein: TIntegerField
      FieldName = 'FK_Textbaustein'
    end
    object cdsA_VersionProbenAnalyseID: TIntegerField
      FieldName = 'ID'
    end
    object cdsA_VersionProbenAnalyseFK_A_VersionText: TIntegerField
      FieldName = 'FK_A_VersionText'
    end
  end
end
