object ProbeData: TProbeData
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  Height = 297
  Width = 657
  object qrProbe: TADOQuery
    Parameters = <>
    Left = 104
    Top = 48
  end
  object prcD_ProbePruefauftragDuplikate: TADOStoredProc
    ProcedureName = 'D_ProbePruefauftragDuplikate'
    Parameters = <>
    Left = 352
    Top = 96
  end
  object prcD_PruefDuplikate: TADOStoredProc
    ProcedureName = 'D_PruefDuplikate'
    Parameters = <>
    Left = 352
    Top = 152
  end
  object prcD_ProbenDuplikate: TADOStoredProc
    ProcedureName = 'D_ProbenDuplikate'
    Parameters = <>
    Left = 352
    Top = 40
  end
end
