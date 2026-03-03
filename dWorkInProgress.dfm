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
      'select top 1 ID from WorkInProgress_V')
    Left = 272
    Top = 104
  end
  object prcU_ArchivedWIP_FakturDatum: TADOStoredProc
    Connection = Conn
    ProcedureName = 'U_ArchivedWIP_FakturDatum'
    Parameters = <>
    Left = 307
    Top = 158
  end
  object prcU_WIP_FakturDatum: TADOStoredProc
    Connection = Conn
    ProcedureName = 'U_WIP_FakturDatum'
    Parameters = <>
    Left = 307
    Top = 206
  end
  object AdapterBindSource1: TAdapterBindSource
    AutoActivate = True
    ScopeMappings = <>
    Left = 552
    Top = 56
  end
  object DataGeneratorAdapter1: TDataGeneratorAdapter
    FieldDefs = <>
    Active = False
    AutoPost = False
    Options = [loptAllowInsert, loptAllowDelete, loptAllowModify]
    Left = 552
    Top = 120
  end
  object BindSourceDB1: TBindSourceDB
    ScopeMappings = <>
    Left = 544
    Top = 216
  end
end
