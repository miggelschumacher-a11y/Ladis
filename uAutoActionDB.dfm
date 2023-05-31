object AutoActionDB: TAutoActionDB
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 317
  Width = 452
  object qrAction: TADOQuery
    Connection = DB
    Parameters = <>
    SQL.Strings = (
      '-- Wird zur Laufzeit gesetzt')
    Left = 72
    Top = 40
  end
  object prcIU_Action: TADOStoredProc
    Connection = DB
    ProcedureName = 'IU_Action'
    Parameters = <>
    Left = 224
    Top = 40
  end
  object prcU_ActionStatus: TADOStoredProc
    Connection = DB
    ProcedureName = 'U_ActionStatus'
    Parameters = <>
    Left = 224
    Top = 104
  end
  object DB: TADOConnection
    LoginPrompt = False
    Left = 72
    Top = 112
  end
end
