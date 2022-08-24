object SyncData: TSyncData
  OldCreateOrder = False
  Height = 150
  Width = 215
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
    Left = 40
    Top = 24
  end
  object qrAuftraege: TADOQuery
    Connection = DB
    CursorType = ctStatic
    Parameters = <
      item
        Name = 'PI'
        Attributes = [paSigned]
        DataType = ftBCD
        Precision = 10
        Size = 19
        Value = Null
      end>
    SQL.Strings = (
      'select Rec_ID,PiNr,P_ULfd,Status'
      'from wpbverlauf'
      'where 1=1'
      ' and PiNr = :PI'
      ''
      '')
    Left = 144
    Top = 24
  end
  object prcProbenExtraFields: TADOStoredProc
    Connection = DB
    ProcedureName = 'IU_ProbenExtraFields'
    Parameters = <
      item
        Name = '@PiNr'
        Attributes = [paNullable]
        DataType = ftWideString
        Size = 10
      end
      item
        Name = '@DruckKz'
        Attributes = [paNullable]
        DataType = ftBCD
        Precision = 6
      end
      item
        Name = '@OnHold'
        Attributes = [paNullable]
        DataType = ftBCD
        Precision = 6
      end
      item
        Name = '@Nachmuster'
        Attributes = [paNullable]
        DataType = ftBCD
        Precision = 6
      end
      item
        Name = '@SPBVers'
        Attributes = [paNullable]
        DataType = ftBCD
        Precision = 6
      end
      item
        Name = '@SPB_PAs'
        Attributes = [paNullable]
        DataType = ftWideString
        Size = 120
      end
      item
        Name = '@SPB_Dat'
        Attributes = [paNullable]
        DataType = ftWideString
        Size = 10
      end
      item
        Name = '@SPB_Beurteilung'
        Attributes = [paNullable]
        DataType = ftWideString
        Size = 2000
      end
      item
        Name = '@ReciD'
        Attributes = [paNullable]
        DataType = ftInteger
        Direction = pdInputOutput
        Precision = 10
      end>
    Left = 40
    Top = 88
  end
end
