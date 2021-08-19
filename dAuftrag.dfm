object AuftragData: TAuftragData
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  Height = 108
  Width = 365
  object cdsPos: TClientDataSet
    Aggregates = <>
    Params = <>
    Left = 96
    Top = 32
  end
  object cdsPosEx: TClientDataSet
    Aggregates = <>
    Params = <>
    Left = 216
    Top = 32
  end
end
