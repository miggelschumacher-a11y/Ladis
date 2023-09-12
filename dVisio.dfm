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
  object prcDoVisioImport: TADOStoredProc
    Connection = Conn
    ProcedureName = 'DoVisioImport'
    Parameters = <>
    Prepared = True
    Left = 232
    Top = 40
  end
  object prcU_VisioImport: TADOStoredProc
    Connection = Conn
    ProcedureName = 'U_VisioImport'
    Parameters = <>
    Left = 232
    Top = 96
  end
  object prcIU_VisioImportPolle: TADOStoredProc
    Connection = Conn
    ProcedureName = 'IU_VisioImportPolle'
    Parameters = <>
    Left = 104
    Top = 168
  end
  object prcDoVisioPolle: TADOStoredProc
    Connection = Conn
    ProcedureName = 'DoVisioPolle'
    Parameters = <>
    Left = 96
    Top = 240
  end
end
