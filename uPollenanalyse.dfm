object PollenanalyseData: TPollenanalyseData
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 261
  Width = 301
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
    Left = 88
    Top = 32
  end
  object qrPDF01: TADOQuery
    Connection = DB
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      '-- Wird zur Laufzeit gesetzt')
    Left = 80
    Top = 96
  end
  object qrKonfig: TADOQuery
    Connection = DB
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      'select * from Konfig')
    Left = 80
    Top = 152
  end
  object qrPDF02: TADOQuery
    Connection = DB
    CursorType = ctStatic
    Parameters = <
      item
        Name = 'ID'
        Attributes = [paSigned]
        DataType = ftInteger
        Precision = 10
        Size = 4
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
      'select PruefberichtDE from PollenAnalyseMst where ID = :ID'
      'union'
      'select PruefberichtEN from PollenAnalyseMst where ID = :ID')
    Left = 176
    Top = 96
  end
  object qrMaxID: TADOQuery
    Connection = DB
    CursorType = ctStatic
    Parameters = <
      item
        Name = 'Status'
        Size = -1
        Value = Null
      end
      item
        Name = 'PI'
        Attributes = [paSigned]
        DataType = ftLargeint
        Precision = 19
        Size = 8
        Value = Null
      end>
    Prepared = True
    SQL.Strings = (
      '// Wird zur Laufzeit ge'#228'ndert'
      'select Max(PollenAnalyseMst.ID) MAX_ID,'
      '       Max(PollenAnalyseMst.Referenz) MAX_REFERENZ'
      'from PollenAnalysePI'
      
        'join PollenAnalyseMst on PollenAnalyseMst.Fk_PollenAnalysePI = P' +
        'ollenAnalysePI.ID'
      '                     and PollenAnalyseMst.Status = :Status'
      'where PollenAnalysePI.PI = :PI'
      '')
    Left = 176
    Top = 152
  end
  object ADOQuery1: TADOQuery
    Connection = DB
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      'select a.*, b.pi from PollenAnalyseMst a '
      'join [dbo].[PollenanalysePI] b on b.id = a.Fk_PollenanalysePI '
      'where 1=1 '
      'and a.Referenz = '#39'1'#39)
    Left = 184
    Top = 32
  end
end
