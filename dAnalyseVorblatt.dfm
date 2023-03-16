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
  object prcIU_AnalyseVorblatt: TADOStoredProc
    ProcedureName = 'IU_Analyse_NM_Vorblatt_V'
    Parameters = <>
    Left = 256
    Top = 40
  end
  object prcD_AnalyseVorblatt: TADOStoredProc
    ProcedureName = 'D_Analyse_NM_Vorblatt_V'
    Parameters = <>
    Left = 432
    Top = 40
  end
end
