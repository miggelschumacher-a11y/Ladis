object WorkInProgressData: TWorkInProgressData
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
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
    Left = 176
    Top = 104
  end
  object prcIU_ArchivedWIP: TADOStoredProc
    Connection = Conn
    ProcedureName = 'IU_ArchivedWIP'
    Parameters = <>
    Left = 176
    Top = 160
  end
  object prcD_ArchivedWIP: TADOStoredProc
    Connection = Conn
    ProcedureName = 'D_ArchivedWIP'
    Parameters = <>
    Left = 176
    Top = 216
  end
  object qrIsArchivEmpty: TADOQuery
    Connection = Conn
    Parameters = <>
    SQL.Strings = (
      'select count(ID) Anz from ArchivedWIP')
    Left = 272
    Top = 104
  end
  object prcU_ArchivedWIP_FakturDatum: TADOStoredProc
    Connection = Conn
    ProcedureName = 'U_ArchivedWIP_FakturDatum'
    Parameters = <>
    Left = 306
    Top = 159
  end
end
