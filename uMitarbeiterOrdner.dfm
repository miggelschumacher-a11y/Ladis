object MitarbeiterOrdnerData: TMitarbeiterOrdnerData
  OldCreateOrder = False
  Height = 217
  Width = 208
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
end
