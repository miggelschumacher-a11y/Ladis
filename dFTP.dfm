object FTP_Data: TFTP_Data
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 263
  Width = 372
  object IdFTP1: TIdFTP
    IPVersion = Id_IPv4
    AutoLogin = False
    NATKeepAlive.UseKeepAlive = True
    NATKeepAlive.IdleTimeMS = 0
    NATKeepAlive.IntervalMS = 0
    ProxySettings.ProxyType = fpcmNone
    ProxySettings.Port = 0
    Left = 272
    Top = 16
  end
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
    Left = 64
    Top = 24
  end
  object qrFTP_VersandDtl: TADOQuery
    Connection = DB
    Parameters = <>
    Left = 64
    Top = 136
  end
  object qrFTP_Versand: TADOQuery
    Connection = DB
    Parameters = <>
    Left = 64
    Top = 88
  end
  object qrArbeit01: TADOQuery
    Connection = DB
    Parameters = <>
    Left = 152
    Top = 80
  end
  object qrLegi: TADOQuery
    Connection = DB
    CursorType = ctStatic
    Parameters = <
      item
        Name = 'KundeNr'
        Attributes = [paSigned]
        DataType = ftInteger
        Precision = 10
        Size = 4
        Value = Null
      end>
    SQL.Strings = (
      'select * from FTP_Legitimation where KundeNr = :KundeNr')
    Left = 256
    Top = 80
  end
  object qrDel: TADOQuery
    Connection = DB
    Parameters = <
      item
        Name = 'ID'
        Attributes = [paSigned]
        DataType = ftInteger
        Precision = 10
        Size = 4
        Value = Null
      end>
    Prepared = True
    SQL.Strings = (
      'Delete from FTP_Versand where ID = :ID')
    Left = 168
    Top = 136
  end
end
