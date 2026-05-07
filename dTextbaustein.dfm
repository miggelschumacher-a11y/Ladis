object TextbausteinDB: TTextbausteinDB
  Height = 519
  Width = 860
  object Conn: TADOConnection
    Left = 64
    Top = 40
  end
  object qrA_Version: TADOQuery
    Connection = Conn
    Parameters = <>
    Left = 63
    Top = 112
  end
  object ADOQuery2: TADOQuery
    Connection = Conn
    Parameters = <>
    Left = 63
    Top = 170
  end
  object ADOQuery3: TADOQuery
    Connection = Conn
    Parameters = <>
    Left = 63
    Top = 228
  end
  object ADOQuery4: TADOQuery
    Connection = Conn
    Parameters = <>
    Left = 63
    Top = 286
  end
  object ADOQuery5: TADOQuery
    Connection = Conn
    Parameters = <>
    Left = 63
    Top = 344
  end
  object cdsA_Version: TClientDataSet
    Aggregates = <>
    Params = <>
    ProviderName = 'dpA_Version'
    Left = 245
    Top = 112
  end
  object dpA_Version: TDataSetProvider
    DataSet = qrA_Version
    Left = 149
    Top = 112
  end
  object prcIU_A_Version: TADOStoredProc
    Connection = Conn
    ProcedureName = 'IU_A_VersionTextbaustein_V'
    Parameters = <>
    Left = 336
    Top = 112
  end
end
