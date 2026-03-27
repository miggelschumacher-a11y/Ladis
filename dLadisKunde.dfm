object LadisKundeData: TLadisKundeData
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 480
  Width = 640
  object Conn: TADOConnection
    LoginPrompt = False
    BeforeConnect = ConnBeforeConnect
    Left = 48
    Top = 16
  end
  object qrKunde: TADOQuery
    Connection = Conn
    Parameters = <>
    Left = 48
    Top = 80
  end
  object qrAlleKunden: TADOQuery
    Connection = Conn
    Parameters = <>
    SQL.Strings = (
      'select * from Kunden')
    Left = 128
    Top = 80
  end
  object prcIU_LadisKunde: TADOStoredProc
    Connection = Conn
    ProcedureName = 'IU_LadisKunde'
    Parameters = <>
    Left = 48
    Top = 152
  end
  object prcD_LadisKunde: TADOStoredProc
    Connection = Conn
    ProcedureName = 'D_Kunde'
    Parameters = <>
    Left = 48
    Top = 216
  end
end
