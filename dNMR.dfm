object NMR_Data: TNMR_Data
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 280
  Width = 364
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
    Left = 48
    Top = 24
  end
  object qrMessErgebnis: TADOQuery
    Connection = DB
    CursorType = ctStatic
    DataSource = srcMessung
    Parameters = <
      item
        Name = 'ID'
        Attributes = [paSigned, paNullable]
        DataType = ftLargeint
        Precision = 19
        Size = 8
        Value = '0'
      end>
    SQL.Strings = (
      'SELECT ID'
      '      ,ParaName'
      '      ,Unit'
      '      ,Wert'
      '      ,WertExt'
      '      ,vmax'
      '      ,vmin'
      '      ,lod'
      '      ,loq'
      '      ,FK_NMR_Messung'
      '  FROM NMR_Quantification_V'
      '  where FK_NMR_Messung = :ID')
    Left = 208
    Top = 112
  end
  object qrParaName: TADOQuery
    Connection = DB
    CursorType = ctStatic
    DataSource = srcAnalyse
    Parameters = <
      item
        Name = 'ID'
        Attributes = [paSigned]
        DataType = ftLargeint
        Precision = 19
        Size = 8
        Value = Null
      end>
    SQL.Strings = (
      'SELECT '
      '      ParameterNameEN'
      '  FROM NMR_AnalysePara_V'
      '  where FK_Analyse = :ID')
    Left = 208
    Top = 184
  end
  object qrAnalyse: TADOQuery
    Connection = DB
    CursorType = ctStatic
    AfterOpen = qrAnalyseAfterOpen
    Parameters = <>
    SQL.Strings = (
      'SELECT ID'
      '      ,AnalyseNr'
      '      ,AngelegtAm'
      '      ,AngelegtVon'
      '  FROM NMR_Analyse_V')
    Left = 48
    Top = 184
  end
  object srcAnalyse: TDataSource
    DataSet = qrAnalyse
    Left = 128
    Top = 184
  end
  object srcMessung: TDataSource
    DataSet = qrMessung
    Left = 128
    Top = 112
  end
  object qrMail: TADOQuery
    Connection = DB
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      'select * from NMR_Mail_V')
    Left = 208
    Top = 40
  end
  object qrMessung: TADOQuery
    Connection = DB
    CursorType = ctStatic
    AfterOpen = qrMessungAfterOpen
    Parameters = <
      item
        Name = 'PI'
        Attributes = [paSigned]
        DataType = ftLargeint
        Precision = 19
        Size = 8
        Value = Null
      end
      item
        Name = 'AnalyseNr'
        Attributes = [paSigned, paNullable]
        DataType = ftInteger
        Precision = 10
        Size = 4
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
      
        'SELECT Max(ID) ID, PI, AnalyseNr, Max(Version) MaxVersion, Statu' +
        's FROM NMR_Messung_V'
      'where PI = :PI'
      '  and AnalyseNr = :AnalyseNr'
      '  and Status = :Status'
      'group by PI, AnalyseNr, Status'
      '')
    Left = 48
    Top = 112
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
        DataType = ftLargeint
        Precision = 19
        Size = 8
        Value = Null
      end>
    SQL.Strings = (
      'update NMR_Messung_V set'
      '  Status = :Status'
      'where ID = :ID')
    Left = 128
    Top = 42
  end
end
