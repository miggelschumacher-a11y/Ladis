object ErgebnisTextData: TErgebnisTextData
  OldCreateOrder = False
  Height = 150
  Width = 215
  object DB: TADOConnection
    LoginPrompt = False
    Provider = 'SQLOLEDB.1'
    BeforeConnect = DBBeforeConnect
    Left = 32
    Top = 16
  end
  object qrErgebnisText: TADOQuery
    Connection = DB
    Parameters = <
      item
        Name = 'Nummer'
        DataType = ftInteger
        Value = Null
      end>
    Prepared = True
    SQL.Strings = (
      'select * from ztmp_ergebnis_text_2015'
      'where Nummer = :Nummer')
    Left = 136
    Top = 16
  end
end
