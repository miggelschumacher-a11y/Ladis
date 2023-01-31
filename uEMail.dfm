object Email: TEmail
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  Height = 259
  Width = 479
  object IdSMTP1: TIdSMTP
    Host = '172.31.100.8'
    SASLMechanisms = <>
    Left = 104
    Top = 56
  end
  object IdMessage1: TIdMessage
    AttachmentEncoding = 'UUE'
    BccList = <>
    CCList = <>
    Encoding = meDefault
    FromList = <
      item
      end>
    Recipients = <>
    ReplyTo = <>
    ConvertPreamble = True
    Left = 40
    Top = 56
  end
  object qrEmail: TADOQuery
    Connection = DB
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      '-- Wird zur Laufzeit gesetzt'
      'select e.*'
      '  from kundeEmail e'
      '  join kunden k on k.Rec_id = e.FK_Kunde'
      '  where 1=1')
    Left = 32
    Top = 112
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
    Left = 192
    Top = 56
  end
  object exInsert: TADOQuery
    Connection = DB
    Parameters = <
      item
        Name = 'FK_Kunde'
        Attributes = [paSigned]
        DataType = ftBCD
        Precision = 20
        Size = 19
        Value = Null
      end
      item
        Name = 'EmailTyp'
        DataType = ftWideString
        NumericScale = 255
        Precision = 255
        Size = 25
        Value = Null
      end
      item
        Name = 'Email'
        Attributes = [paNullable]
        DataType = ftWideString
        NumericScale = 255
        Precision = 255
        Size = 100
        Value = Null
      end
      item
        Name = 'Aktiv'
        Attributes = [paSigned, paNullable]
        DataType = ftInteger
        Precision = 10
        Size = 4
        Value = Null
      end
      item
        Name = 'ID'
        Attributes = [paSigned, paNullable]
        DataType = ftInteger
        Direction = pdReturnValue
        Precision = 10
        Size = 4
        Value = Null
      end>
    SQL.Strings = (
      'INSERT INTO [dbo].[KundeEmail]'
      '           ([FK_Kunde]'
      '           ,[EmailTyp]'
      '           ,[Email]'
      '           ,[Aktiv])'
      '     VALUES'
      '           (:FK_Kunde'
      '           ,:EmailTyp'
      '           ,:Email'
      '           ,:Aktiv)   set :ID = scope_identity()')
    Left = 144
    Top = 112
  end
  object prcIU_EmailAdresse: TADOStoredProc
    Connection = DB
    ProcedureName = 'IU_EmailAdresse'
    Parameters = <
      item
        Name = '@RETURN_VALUE'
        DataType = ftInteger
        Direction = pdReturnValue
        Precision = 10
        Value = Null
      end
      item
        Name = '@ID'
        Attributes = [paNullable]
        DataType = ftInteger
        Precision = 10
        Value = Null
      end
      item
        Name = '@EmailTyp'
        Attributes = [paNullable]
        DataType = ftWideString
        Size = 25
        Value = Null
      end
      item
        Name = '@Email'
        Attributes = [paNullable]
        DataType = ftWideString
        Size = 100
        Value = Null
      end
      item
        Name = '@Aktiv'
        Attributes = [paNullable]
        DataType = ftInteger
        Precision = 10
        Value = Null
      end
      item
        Name = '@KundeNummer'
        Attributes = [paNullable]
        DataType = ftInteger
        Precision = 10
        Value = Null
      end
      item
        Name = '@AngelegtAm'
        Attributes = [paNullable]
        DataType = ftDateTime
        Value = Null
      end
      item
        Name = '@AngelegtVon'
        Attributes = [paNullable]
        DataType = ftWideString
        Size = 25
        Value = Null
      end
      item
        Name = '@ReturnID'
        Attributes = [paNullable]
        DataType = ftInteger
        Direction = pdOutput
        Precision = 10
        Value = Null
      end>
    Prepared = True
    Left = 312
    Top = 120
  end
  object prcD_EmailAdresse: TADOStoredProc
    Connection = DB
    ProcedureName = 'D_EmailAdresse'
    Parameters = <
      item
        Name = '@ID'
        Attributes = [paNullable]
        DataType = ftInteger
        Precision = 10
        Value = Null
      end>
    Prepared = True
    Left = 304
    Top = 184
  end
end
