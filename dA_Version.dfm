object A_VersionData: TA_VersionData
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 332
  Width = 685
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
    Params = <>
    ProviderName = 'dpA_VersionText'
    Left = 528
    Top = 112
  end
  object dpA_VersionText: TDataSetProvider
    DataSet = qrA_VersionText
    Left = 408
    Top = 112
  end
end
