object KonfigData: TKonfigData
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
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
  object qrBarCode: TADOQuery
    Connection = DB
    Parameters = <>
    Prepared = True
    Left = 176
    Top = 96
  end
  object IU_Barcode: TADOStoredProc
    Connection = DB
    ProcedureName = 'IU_Barcode'
    Parameters = <>
    Left = 288
    Top = 96
  end
end
