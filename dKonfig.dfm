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
  object qrCEO: TADOQuery
    Connection = DB
    Parameters = <>
    SQL.Strings = (
      'select * from  Label'
      'where id = (SELECT Max(id) ID'
      '            FROM Label'
      '           where Klassifikation01 = '#39'CEO'#39
      '             and GueltigAb<getDate())')
    Left = 88
    Top = 96
  end
end
