object StrukturData: TStrukturData
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 275
  Width = 486
  object Conn: TADOConnection
    LoginPrompt = False
    BeforeConnect = ConnBeforeConnect
    Left = 112
    Top = 16
  end
  object qrStrukturEx: TADOQuery
    Connection = Conn
    OnNewRecord = qrStrukturExNewRecord
    Parameters = <>
    Left = 112
    Top = 88
  end
  object prcIU_StrukturEx: TADOStoredProc
    Connection = Conn
    ProcedureName = 'IU_StrukturEx'
    Parameters = <>
    Left = 112
    Top = 160
  end
  object prcDeleteStruktur: TADOStoredProc
    Connection = Conn
    ProcedureName = 'D_Struktur'
    Parameters = <>
    Left = 256
    Top = 168
  end
end
