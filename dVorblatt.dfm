object VorblattDB: TVorblattDB
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 331
  Width = 520
  object qrVorblatt: TADOQuery
    Connection = DataDB.MainCon
    Parameters = <>
    Left = 72
    Top = 40
  end
  object prcIU_Vorblatt: TADOStoredProc
    Connection = DataDB.MainCon
    ProcedureName = 'IU_Vorblatt'
    Parameters = <>
    Left = 232
    Top = 40
  end
end
