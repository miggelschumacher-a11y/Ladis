object HeristoData: THeristoData
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 409
  Width = 604
  object DB: TADOConnection
    LoginPrompt = False
    BeforeConnect = DBBeforeConnect
    Left = 112
    Top = 56
  end
  object qrHeristo: TADOQuery
    Connection = DB
    OnNewRecord = qrHeristoNewRecord
    Parameters = <>
    Left = 112
    Top = 120
  end
  object qrTmp: TADOQuery
    Connection = DB
    Parameters = <>
    Left = 112
    Top = 184
  end
  object qrPara: TADOQuery
    Connection = DB
    OnNewRecord = qrHeristoNewRecord
    Parameters = <>
    SQL.Strings = (
      'select * from Heristo_Parameter')
    Left = 208
    Top = 120
  end
end
