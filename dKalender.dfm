object KalenderData: TKalenderData
  OldCreateOrder = False
  Height = 273
  Width = 328
  object DB: TADOConnection
    LoginPrompt = False
    Provider = 'SQLOLEDB.1'
    BeforeConnect = DBBeforeConnect
    Left = 72
    Top = 48
  end
  object qrFeiertage: TADOQuery
    Connection = DB
    CursorType = ctStatic
    Parameters = <
      item
        Name = 'Von'
        DataType = ftDateTime
        NumericScale = 255
        Precision = 255
        Size = 10
        Value = Null
      end
      item
        Name = 'Bis'
        DataType = ftDateTime
        NumericScale = 255
        Precision = 255
        Size = 10
        Value = Null
      end>
    SQL.Strings = (
      #9#9'select count(*) Feiertage  from a_kalender'
      '         where ort = 0 -- Bremen'
      '           and feiertag = 1'
      #9#9'   and tagnum < 6 -- 6 = Samstag'
      '           and datum between :Von and :Bis')
    Left = 72
    Top = 104
  end
end
