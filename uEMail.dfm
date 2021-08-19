object Email: TEmail
  OldCreateOrder = False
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
    ConnectionString = 
      'Provider=SQLOLEDB.1;Password=Winter2015!;Persist Security Info=T' +
      'rue;User ID=ladis;Initial Catalog=Ladis;Data Source=EDEUBREAPP00' +
      '3\SQLBRE03;Use Procedure for Prepare=1;Auto Translate=True;Packe' +
      't Size=4096;Workstation ID=ESEBREPC041;Use Encryption for Data=F' +
      'alse;Tag with column collation when possible=False'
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
end
