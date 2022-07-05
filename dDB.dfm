object DataDB: TDataDB
  OldCreateOrder = False
  Height = 373
  Width = 438
  object DB: TADOConnection
    Connected = True
    ConnectionString = 
      'Provider=SQLOLEDB.1;Password=Winter2015!;Persist Security Info=T' +
      'rue;User ID=ladis;Initial Catalog=Test_Ladis;Data Source=EDEUBRE' +
      'APP003\SQLBRE03;Use Procedure for Prepare=1;Auto Translate=True;' +
      'Packet Size=4096;Workstation ID=ESEBREPC041;Use Encryption for D' +
      'ata=False;Tag with column collation when possible=False'
    IsolationLevel = ilReadCommitted
    LoginPrompt = False
    Provider = 'SQLOLEDB.1'
    BeforeConnect = DBBeforeConnect
    Left = 72
    Top = 32
  end
  object qrPI: TADOQuery
    Connection = DB
    CursorType = ctStatic
    AfterOpen = qrPIAfterOpen
    Parameters = <
      item
        Name = 'Datum'
        Attributes = [paNullable]
        DataType = ftWideString
        NumericScale = 255
        Precision = 255
        Size = 10
        Value = Null
      end>
    SQL.Strings = (
      
        'SELECT * FROM PI_Control  WITH (ROWLOCK HOLDLOCK ) WHERE Datum =' +
        ' :Datum')
    Left = 152
    Top = 32
  end
  object qrTmp: TADOQuery
    Connection = DB
    Parameters = <>
    Left = 72
    Top = 104
  end
end
