object LaborDaten: TLaborDaten
  OldCreateOrder = True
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
    LoginPrompt = False
    AfterConnect = ConnectionAfterConnect
    Left = 72
    Top = 32
  end
  object prcIU_wpruef_inout: TADOStoredProc
    Connection = Connection
    ProcedureName = 'IU_wpruef_inout'
    Parameters = <>
    Prepared = True
    Left = 120
    Top = 160
  end
  object qrPruefInOut_CheckOhneBefund_V: TADOQuery
    Connection = Connection
    Parameters = <>
    Left = 224
    Top = 96
  end
  object prcU_wpruef_inout_OhneBefundStatus: TADOStoredProc
    Connection = Connection
    ProcedureName = 'U_wpruef_inout_OhneBefundStatus'
    Parameters = <>
    Prepared = True
    Left = 128
    Top = 224
  end
end
