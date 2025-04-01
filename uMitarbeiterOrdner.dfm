object MitarbeiterOrdnerData: TMitarbeiterOrdnerData
  OldCreateOrder = False
  Height = 386
  Width = 405
  object qrOrdnerMA: TADOQuery
    Connection = DataDB.MitarbeiterCon
    CursorType = ctStatic
    Parameters = <
      item
        Name = 'RefMitarbeiter'
        Attributes = [paNullable]
        DataType = ftWideString
        NumericScale = 255
        Precision = 255
        Size = 60
        Value = Null
      end>
    Prepared = True
    SQL.Strings = (
      '-- Wird zur Laufzeit geaendert'
      'select * from MitarbeiterOrdner'
      'where RefMitarbeiter = :RefMitarbeiter')
    Left = 56
    Top = 88
  end
  object upOrdnerMA: TADOQuery
    Connection = DataDB.MitarbeiterCon
    CursorType = ctStatic
    Parameters = <
      item
        Name = 'RefMitarbeiter'
        Attributes = [paNullable]
        DataType = ftWideString
        NumericScale = 255
        Precision = 255
        Size = 60
        Value = Null
      end>
    Prepared = True
    SQL.Strings = (
      '-- Wird zur Laufzeit geaendert'
      'select * from MitarbeiterOrdner'
      'where RefMitarbeiter = :RefMitarbeiter')
    Left = 56
    Top = 144
  end
  object prcIU_MitarbeiterOrdner: TADOStoredProc
    Connection = DataDB.MitarbeiterCon
    ProcedureName = 'IU_MitarbeiterOrdner'
    Parameters = <>
    Left = 176
    Top = 88
  end
end
