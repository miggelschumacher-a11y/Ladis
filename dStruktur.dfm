object StrukturData: TStrukturData
  OnCreate = DataModuleCreate
  Height = 275
  Width = 486
  object Conn: TADOConnection
    Left = 112
    Top = 16
  end
  object qrStruktur: TADOQuery
    Connection = Conn
    Parameters = <>
    Left = 112
    Top = 88
  end
  object IU_Struktur: TADOStoredProc
    Connection = Conn
    Parameters = <>
    Left = 112
    Top = 160
  end
end
