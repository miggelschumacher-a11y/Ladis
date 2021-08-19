object PB_VersandData: TPB_VersandData
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  Height = 320
  Width = 454
  object cdEmail: TClientDataSet
    Aggregates = <>
    FieldDefs = <
      item
        Name = 'ID'
        Attributes = [faReadonly]
        DataType = ftAutoInc
      end
      item
        Name = 'DB_ID'
        DataType = ftInteger
      end
      item
        Name = 'Email'
        DataType = ftString
        Size = 100
      end
      item
        Name = 'OK'
        DataType = ftBoolean
      end>
    IndexDefs = <
      item
        Name = 'IDX_01'
        Fields = 'ID'
      end
      item
        Name = 'IDX_02'
        Fields = 'Email'
        Options = [ixUnique]
      end>
    Params = <>
    StoreDefs = True
    AfterOpen = cdEmailAfterOpen
    Left = 56
    Top = 40
  end
  object cdDatei: TClientDataSet
    Aggregates = <>
    Params = <>
    AfterOpen = cdDateiAfterOpen
    Left = 56
    Top = 88
  end
  object DB: TADOConnection
    ConnectionString = 
      'Provider=SQLOLEDB.1;Password=Winter2015!;Persist Security Info=T' +
      'rue;User ID=ladis;Initial Catalog=Ladis;Data Source=EDEUBREAPP00' +
      '3\SQLBRE03;Use Procedure for Prepare=1;Auto Translate=True;Packe' +
      't Size=4096;Workstation ID=ESEBREPC041;Use Encryption for Data=F' +
      'alse;Tag with column collation when possible=False'
    LoginPrompt = False
    Provider = 'SQLOLEDB.1'
    BeforeConnect = DBBeforeConnect
    Left = 184
    Top = 40
  end
  object qrKunde: TADOQuery
    Connection = DB
    CursorType = ctStatic
    Parameters = <
      item
        Name = 'Nummer'
        Attributes = [paSigned]
        DataType = ftInteger
        Precision = 10
        Size = 19
        Value = Null
      end>
    SQL.Strings = (
      'select * from Kunden where Nummer = :Nummer'
      '')
    Left = 264
    Top = 104
  end
end
