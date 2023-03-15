object AnalyseVorblattDB: TAnalyseVorblattDB
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 338
  Width = 599
  object qrAnalyseVorblatt: TADOQuery
    Parameters = <>
    Left = 88
    Top = 40
  end
  object ADOStoredProc1: TADOStoredProc
    Parameters = <>
    Left = 256
    Top = 40
  end
end
