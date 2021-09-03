object LogUserData: TLogUserData
  OldCreateOrder = False
  Height = 242
  Width = 323
  object LogUserDB: TADOConnection
    Connected = True
    ConnectionString = 
      'Provider=SQLOLEDB.1;Password=Winter2015!;Persist Security Info=T' +
      'rue;User ID=ladis;Initial Catalog=Test_Ladis;Data Source=EDEUBRE' +
      'APP003\SQLBRE03;Use Procedure for Prepare=1;Auto Translate=True;' +
      'Packet Size=4096;Workstation ID=ESEBREPC041;Use Encryption for D' +
      'ata=False;Tag with column collation when possible=False'
    LoginPrompt = False
    Provider = 'SQLOLEDB.1'
    BeforeConnect = LogUserDBBeforeConnect
    Left = 64
    Top = 40
  end
  object qrLog: TADOQuery
    Connection = LogUserDB
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      '// Wird zur Laufzeit gesetzt')
    Left = 152
    Top = 40
    object qrLogid: TAutoIncField
      FieldName = 'id'
      ReadOnly = True
    end
    object qrLogzugriffNummer: TBCDField
      FieldName = 'zugriffNummer'
      Precision = 11
      Size = 0
    end
    object qrLogdateIn: TDateTimeField
      FieldName = 'dateIn'
    end
    object qrLogdateOut: TDateTimeField
      FieldName = 'dateOut'
    end
    object qrLogPcNr: TIntegerField
      FieldName = 'PcNr'
    end
    object qrLogPcName: TWideStringField
      FieldName = 'PcName'
      FixedChar = True
    end
    object qrLogUserName: TWideStringField
      FieldName = 'UserName'
      FixedChar = True
      Size = 30
    end
    object qrLogUserVorname: TWideStringField
      FieldName = 'UserVorname'
      FixedChar = True
      Size = 15
    end
    object qrLogIP: TStringField
      FieldName = 'IP'
      Size = 15
    end
  end
  object excDelete: TADOQuery
    Connection = LogUserDB
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      '// Wird zur Laufzeit gesetzt')
    Left = 152
    Top = 112
    object AutoIncField1: TAutoIncField
      FieldName = 'id'
      ReadOnly = True
    end
    object BCDField1: TBCDField
      FieldName = 'zugriffNummer'
      Precision = 11
      Size = 0
    end
    object DateTimeField1: TDateTimeField
      FieldName = 'dateIn'
    end
    object DateTimeField2: TDateTimeField
      FieldName = 'dateOut'
    end
    object WideStringField1: TWideStringField
      FieldName = 'Comments'
      Size = 100
    end
    object IntegerField1: TIntegerField
      FieldName = 'PcNr'
    end
    object WideStringField2: TWideStringField
      FieldName = 'PcName'
      FixedChar = True
    end
    object WideStringField3: TWideStringField
      FieldName = 'UserName'
      FixedChar = True
      Size = 30
    end
    object WideStringField4: TWideStringField
      FieldName = 'UserVorname'
      FixedChar = True
      Size = 15
    end
  end
  object qrPcName: TADOQuery
    Connection = LogUserDB
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      'SELECT distinct'
      '      [PcName]'
      '  FROM [dbo].[login_log]'
      '')
    Left = 216
    Top = 40
  end
  object IdIcmpClient1: TIdIcmpClient
    Protocol = 1
    ProtocolIPv6 = 0
    IPVersion = Id_IPv4
    PacketSize = 1024
    OnReply = IdIcmpClient1Reply
    Left = 64
    Top = 152
  end
end
