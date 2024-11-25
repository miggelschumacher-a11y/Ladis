object PDF_Data: TPDF_Data
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 271
  Width = 260
  object Conn: TADOConnection
    LoginPrompt = False
    BeforeConnect = ConnBeforeConnect
    Left = 72
    Top = 24
  end
  object qrPDF: TADOQuery
    Connection = Conn
    Parameters = <>
    Left = 72
    Top = 88
  end
  object prcIU_PDF: TADOStoredProc
    Connection = Conn
    ProcedureName = 'IU_PDF'
    Parameters = <>
    Left = 72
    Top = 144
  end
end
