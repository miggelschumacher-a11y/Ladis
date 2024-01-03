object LaborDaten: TLaborDaten
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 333
  Width = 465
  object qrPruefInOut: TADOQuery
    Connection = Connection
    Parameters = <>
    Left = 72
    Top = 96
  end
  object Connection: TADOConnection
    Left = 72
    Top = 32
  end
end
