object ProbenTypData: TProbenTypData
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 436
  Width = 634
  object cdsProbe: TClientDataSet
    Aggregates = <>
    Params = <>
    BeforeDelete = cdsProbeBeforeDelete
    Left = 56
    Top = 24
  end
  object cdsProbePruefauftrag: TClientDataSet
    Aggregates = <>
    MasterFields = 'PI'
    MasterSource = srcProbe
    PacketRecords = 0
    Params = <>
    Left = 56
    Top = 88
  end
  object cdsWD: TClientDataSet
    Aggregates = <>
    MasterFields = 'PI'
    MasterSource = srcProbe
    PacketRecords = 0
    Params = <>
    Left = 56
    Top = 204
  end
  object cdsNU: TClientDataSet
    Aggregates = <>
    MasterFields = 'PI'
    MasterSource = srcProbe
    PacketRecords = 0
    Params = <>
    Left = 56
    Top = 148
  end
  object srcProbe: TDataSource
    DataSet = cdsProbe
    Left = 208
    Top = 24
  end
  object cdsPruef: TClientDataSet
    Aggregates = <>
    MasterFields = 'PI;PseudoULfd'
    MasterSource = srcProbePruefauftrag
    PacketRecords = 0
    Params = <>
    Left = 56
    Top = 256
  end
  object srcProbePruefauftrag: TDataSource
    DataSet = cdsProbePruefauftrag
    Left = 208
    Top = 80
  end
  object cdsMesswert: TClientDataSet
    Aggregates = <>
    MasterFields = 'PI;ULfd'
    MasterSource = srcPruef
    PacketRecords = 0
    Params = <>
    Left = 56
    Top = 312
  end
  object srcPruef: TDataSource
    DataSet = cdsPruef
    Left = 184
    Top = 256
  end
  object cdsBestGrenze: TClientDataSet
    Aggregates = <>
    MasterFields = 'PI;ULfd'
    MasterSource = srcPruef
    PacketRecords = 0
    Params = <>
    Left = 56
    Top = 368
  end
end
