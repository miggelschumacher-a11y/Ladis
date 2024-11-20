object ParameterData: TParameterData
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 380
  Width = 615
  object cdsParaMst: TClientDataSet
    Aggregates = <>
    Params = <>
    AfterOpen = cdsParaMstAfterOpen
    Left = 88
    Top = 48
  end
  object cdsParaDtl: TClientDataSet
    Aggregates = <>
    MasterFields = 'ParaName'
    MasterSource = srcMst
    PacketRecords = 0
    Params = <>
    AfterOpen = cdsParaDtlAfterOpen
    Left = 88
    Top = 112
  end
  object srcMst: TDataSource
    DataSet = cdsParaMst
    Left = 184
    Top = 48
  end
  object Conn: TADOConnection
    LoginPrompt = False
    BeforeConnect = ConnBeforeConnect
    Left = 320
    Top = 48
  end
  object qrFixParaEx: TADOQuery
    Connection = Conn
    OnNewRecord = qrFixParaExNewRecord
    Parameters = <>
    Left = 320
    Top = 104
  end
  object prcIU_FixparaEx: TADOStoredProc
    Connection = Conn
    ProcedureName = 'IU_FixParaEx'
    Parameters = <>
    Left = 320
    Top = 160
  end
end
