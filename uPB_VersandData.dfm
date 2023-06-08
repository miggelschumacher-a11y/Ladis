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
  object qrKunde: TADOQuery
    Connection = DataDB.DB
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
