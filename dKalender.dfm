object KalenderData: TKalenderData
  OldCreateOrder = False
  Height = 273
  Width = 328
  object DB: TADOConnection
    ConnectionString = 
      'Provider=SQLOLEDB.1;Password=Winter2015!;Persist Security Info=T' +
      'rue;User ID=ladis;Initial Catalog=Ladis;Data Source=EDEUBREAPP00' +
      '3\SQLBRE03;Use Procedure for Prepare=1;Auto Translate=True;Packe' +
      't Size=4096;Workstation ID=ESEBREPC041;Use Encryption for Data=F' +
      'alse;Tag with column collation when possible=False'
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
