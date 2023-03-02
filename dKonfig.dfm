object KonfigData: TKonfigData
  OldCreateOrder = False
  Height = 340
  Width = 528
  object DB: TADOConnection
    LoginPrompt = False
    BeforeConnect = DBBeforeConnect
    Left = 88
    Top = 48
  end
  object qrKonfig: TADOQuery
    Connection = DB
    Parameters = <>
    SQL.Strings = (
      '// Wird zur Laufzeit gesetzt'
      '')
    Left = 88
    Top = 96
  end
end
