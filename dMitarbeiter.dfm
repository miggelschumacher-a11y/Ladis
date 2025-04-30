object MitarbeiterData: TMitarbeiterData
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 343
  Width = 397
  object Conn: TADOConnection
    LoginPrompt = False
    BeforeConnect = ConnBeforeConnect
    Left = 64
    Top = 24
  end
  object qrMitarbeiter: TADOQuery
    Connection = Conn
    Parameters = <>
    Left = 64
    Top = 72
  end
  object IU_Mitarbeiter: TADOStoredProc
    Connection = Conn
    Parameters = <>
    Left = 64
    Top = 120
  end
end
