object VisioDB: TVisioDB
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  Height = 439
  Width = 774
  object Conn: TADOConnection
    LoginPrompt = False
    BeforeConnect = ConnBeforeConnect
    Left = 104
    Top = 40
  end
  object qrVisioImport: TADOQuery
    Connection = Conn
    Parameters = <>
    Prepared = True
    SQL.Strings = (
      '-- Wird zur Laufzeit gesetzt')
    Left = 104
    Top = 104
  end
  object prcIU_VisioImport: TADOStoredProc
    Connection = Conn
    ProcedureName = 'IU_VisioImport'
    Parameters = <>
    Prepared = True
    Left = 232
    Top = 40
  end
end
