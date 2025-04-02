object ChangeLogData: TChangeLogData
  OldCreateOrder = False
  Height = 283
  Width = 242
  object Conn: TADOConnection
    LoginPrompt = False
    BeforeConnect = ConnBeforeConnect
    Left = 56
    Top = 32
  end
  object qrLog: TADOQuery
    Connection = Conn
    Parameters = <>
    Left = 56
    Top = 88
  end
  object prcIU_Log: TADOStoredProc
    Connection = Conn
    ProcedureName = 'IU_ChangeLog'
    Parameters = <>
    Left = 56
    Top = 144
  end
  object cdsCmp: TClientDataSet
    Aggregates = <>
    Params = <>
    Left = 152
    Top = 88
  end
end
