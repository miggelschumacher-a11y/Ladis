object PollenanalyseData: TPollenanalyseData
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 261
  Width = 301
  object qrPDF01: TADOQuery
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      '-- Wird zur Laufzeit gesetzt')
    Left = 80
    Top = 96
  end
  object qrKonfig: TADOQuery
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      'select * from Konfig')
    Left = 80
    Top = 152
  end
  object qrPDF02: TADOQuery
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
  object Connection: TADOConnection
    LoginPrompt = False
    BeforeConnect = ConnectionBeforeConnect
    Left = 80
    Top = 24
  end
end
