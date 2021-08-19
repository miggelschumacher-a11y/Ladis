object MitarbeiterOrdnerData: TMitarbeiterOrdnerData
  OldCreateOrder = False
  Height = 217
  Width = 208
  object DB: TADOConnection
    Connected = True
    ConnectionString = 
      'Provider=SQLOLEDB.1;Password=Winter2015!;Persist Security Info=T' +
      'rue;User ID=ladis;Initial Catalog=Test_Ladis;Data Source=EDEUBRE' +
      'APP003\SQLBRE03;Use Procedure for Prepare=1;Auto Translate=True;' +
      'Packet Size=4096;Workstation ID=ESEBREPC041;Use Encryption for D' +
      'ata=False;Tag with column collation when possible=False'
    LoginPrompt = False
    Provider = 'SQLOLEDB.1'
    BeforeConnect = DBBeforeConnect
    Left = 56
    Top = 32
  end
  object qrOrdnerMA: TADOQuery
    Connection = DB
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
    Connection = DB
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
