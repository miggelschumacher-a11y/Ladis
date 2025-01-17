object WorkInProgressData: TWorkInProgressData
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  Height = 405
  Width = 435
  object Conn: TADOConnection
    LoginPrompt = False
    Left = 96
    Top = 48
  end
  object qrWIP: TADOQuery
    Connection = Conn
    Parameters = <>
    Left = 96
    Top = 104
  end
  object IU_WIP: TADOStoredProc
    Connection = Conn
    ProcedureName = 'IU_WorkInProgress'
    Parameters = <>
    Left = 96
    Top = 160
  end
  object D_WIP: TADOStoredProc
    Connection = Conn
    ProcedureName = 'D_WorkInProgress'
    Parameters = <>
    Left = 96
    Top = 216
  end
end
