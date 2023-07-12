object C13data: TC13data
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 244
  Width = 215
  object DB: TADOConnection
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
    Top = 24
  end
  object qrFindAnalyse: TADOQuery
    Connection = DB
    CursorType = ctStatic
    Parameters = <
      item
        Name = 'AnalyseNr'
        Attributes = [paNullable]
        DataType = ftWideString
        NumericScale = 255
        Precision = 255
        Size = 20
        Value = #39#39
      end>
    SQL.Strings = (
      'select * from C13_Analyse where AnalyseNr = :AnalyseNr')
    Left = 136
    Top = 24
  end
  object qrPI: TADOQuery
    Connection = DB
    CursorType = ctStatic
    Parameters = <
      item
        Name = 'PI'
        Attributes = [paSigned, paNullable]
        DataType = ftString
        Size = 10
        Value = Null
      end
      item
        Name = 'AnalyseNr'
        Attributes = [paSigned]
        DataType = ftLargeint
        Precision = 19
        Size = 8
        Value = Null
      end
      item
        Name = 'Status'
        Attributes = [paNullable]
        DataType = ftWideString
        NumericScale = 255
        Precision = 255
        Size = 25
        Value = Null
      end>
    SQL.Strings = (
      '// Wird zur Laufzeit gesetzt'
      'select'
      '       [ID]'
      '      ,[PI]'
      '      ,[AngelegtAm]'
      '      ,[AngelegtVon]'
      '      ,[Protein]'
      '      ,[Honig]'
      '      ,[Fructose]'
      '      ,[Glucose]'
      '      ,[Disaccharide]'
      '      ,[Trisaccharide]'
      '      ,[Oligosaccharide]'
      '      ,[Delta_F_G]'
      '      ,[Delta_max]'
      '      ,[PRZ_C4_Zucker]'
      '      ,[F_G_Verh'#228'ltnis]'
      '      ,[DS_Anteil]'
      '      ,[TS_Anteil]'
      '      ,[OS_Anteil]'
      '      ,[Ergebnis]'
      '      ,[Bemerkung]'
      '      ,[GeaendertAm]'
      '      ,[GeaendertVon]'
      '      ,[AnalyseNr]'
      '      ,[Status]'
      '      ,[AI_01]'
      '      ,[AI_02]'
      '      ,[AI_03]'
      'from C13'
      'where 1=1'
      'and PI = :PI'
      'and AnalyseNr = :AnalyseNr'
      'and Status = :Status')
    Left = 56
    Top = 80
  end
  object upStatus: TADOQuery
    Connection = DB
    Parameters = <
      item
        Name = 'Status'
        Attributes = [paNullable]
        DataType = ftWideString
        NumericScale = 255
        Precision = 255
        Size = 25
        Value = Null
      end
      item
        Name = 'ID'
        Attributes = [paSigned]
        DataType = ftInteger
        Precision = 10
        Size = 4
        Value = Null
      end>
    SQL.Strings = (
      'update C13 set'
      '  Status = :Status'
      'where ID = :ID')
    Left = 136
    Top = 80
  end
  object qrMail: TADOQuery
    Connection = DB
    Parameters = <>
    SQL.Strings = (
      'select * from C13_Mail')
    Left = 56
    Top = 136
  end
  object upTextNr: TADOQuery
    Connection = DB
    Parameters = <>
    SQL.Strings = (
      '// Wird zur Laufzeit gesetzt')
    Left = 136
    Top = 136
  end
end
