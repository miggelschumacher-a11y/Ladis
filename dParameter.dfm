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
end
