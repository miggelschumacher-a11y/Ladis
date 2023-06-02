object dUniLabSql: TdUniLabSql
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 278
  Width = 454
  object UniLabCon: TADOConnection
    IsolationLevel = ilReadCommitted
    KeepConnection = False
    LoginPrompt = False
    Provider = 'SQLOLEDB.1'
    AfterConnect = UniLabConAfterConnect
    BeforeConnect = UniLabConBeforeConnect
    Left = 48
    Top = 24
  end
  object Query: TADOQuery
    Connection = DataDB.MainCon
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      
        '--SELECT ID, SampleCode, RqiValue, RequestCode, RqiiInfo, RtgkAr' +
        'tikelnummer, Status, RqDescription'
      '--FROM csm_anfrage_master;')
    Left = 196
    Top = 32
  end
  object qrMaster: TADOQuery
    Connection = DataDB.MainCon
    CursorType = ctStatic
    AfterOpen = qrMasterAfterOpen
    AfterScroll = qrMasterAfterScroll
    Parameters = <>
    SQL.Strings = (
      '-- Wird zur Laufzeit ge'#228'ndert!'
      
        'SELECT ID, SampleCode, RqiValue, RequestCode, RqiiInfo, RtgkArti' +
        'kelnummer, Status, RqDescription, KundenNr'
      'FROM csm_anfrage_master;')
    Left = 40
    Top = 96
  end
  object qrDetail: TADOQuery
    Connection = DataDB.MainCon
    CursorType = ctStatic
    AfterOpen = qrDetailAfterOpen
    Parameters = <
      item
        Name = 'ID'
        Attributes = [paSigned]
        DataType = ftInteger
        Precision = 10
        Size = 4
        Value = Null
      end>
    SQL.Strings = (
      'select'
      '     d.id'
      ',        d.HighLimit'
      #9'   ,d.Methode'
      #9'   ,d.Codierung'
      #9'   ,d.Ergebnis'
      #9'   ,d.Einheit'
      '       ,p.CSM_Parameter'
      #9'   ,p.LadisAnalyseNr'
      #9'   ,p.LadisSatz'
      #9'   ,d.ID DETAIL_ID'
      #9'   ,p.ID SATZ_ID'
      #9'   ,d.FK_Master'
      #9'   ,d.FK_Parameter'
      #9'   ,d.Status'
      '  from CSM_Detail d'
      '  join CSM_Parameter_LadisSatz P on p.ID = d.FK_Parameter'
      '  where d.FK_Master = :ID'
      'order by d.FK_Master, d.ID;'
      '')
    Left = 40
    Top = 152
  end
  object qrHistMaster: TADOQuery
    Connection = DataDB.MainCon
    CursorType = ctStatic
    AfterOpen = qrHistMasterAfterOpen
    BeforeDelete = qrHistMasterBeforeDelete
    Parameters = <>
    SQL.Strings = (
      '-- Wird zur Laufzeit ge'#228'ndert'
      'SELECT [ID]'
      '      ,[Daten]'
      '      ,[AbsenderEmail]'
      '      ,[EmpfaengerEmail]'
      '      ,[VersendetAm]'
      '      ,[Dateiname]'
      '      ,[Typ]'
      '  FROM [VersandHistorie]')
    Left = 196
    Top = 88
  end
  object qrEmail: TADOQuery
    Connection = DataDB.MainCon
    CursorType = ctStatic
    AfterOpen = qrEmailAfterOpen
    BeforeInsert = qrEmailBeforeEdit
    BeforeEdit = qrEmailBeforeEdit
    BeforeDelete = qrEmailBeforeEdit
    OnNewRecord = qrEmailNewRecord
    Parameters = <>
    Prepared = True
    SQL.Strings = (
      'SELECT [ID]'
      '      ,[Email]'
      '      ,[Status]'
      '      ,[Klassifikation01]'
      '      ,[Klassifikation02]'
      '  FROM [VersandEmailAdresse]')
    Left = 196
    Top = 152
  end
  object qrParameter: TADOQuery
    Connection = DataDB.MainCon
    CursorType = ctStatic
    AfterOpen = qrParameterAfterOpen
    BeforeDelete = qrParameterBeforeDelete
    BeforeRefresh = qrParameterBeforeRefresh
    Parameters = <>
    SQL.Strings = (
      'SELECT LS.ID'
      '      ,LS.CSM_Parameter'
      '      ,LS.LadisSatz'
      '      ,LS.HighLimit'
      '      ,LS.LadisAnalyseNr'
      #9'    ,LI.test_id'
      #9'    ,LI.testcode'
      '   '#9'  ,LI.categoryDesc'
      ''
      '  FROM CSM_Parameter_LadisSatz LS'
      '  left join wLIMS_Tests_Src LI on LI.site_id = LS.site_id'
      '                              and LI.SchemaName = LS.SchemaName'
      #9#9#9#9#9#9#9'  and LI.test_id = LS.test_id'
      '  order by LS.CSM_Parameter')
    Left = 276
    Top = 88
    object qrParameterID: TAutoIncField
      FieldName = 'ID'
      ReadOnly = True
    end
    object qrParameterCSM_Parameter: TStringField
      DisplayWidth = 30
      FieldName = 'CSM_Parameter'
      Size = 50
    end
    object qrParameterLadisSatz: TIntegerField
      DisplayLabel = 'Satz'
      FieldName = 'LadisSatz'
    end
    object qrParametercalcBezeichnung: TStringField
      DisplayLabel = 'Bezeichnung'
      DisplayWidth = 50
      FieldKind = fkCalculated
      FieldName = 'calcBezeichnung'
      Size = 50
      Calculated = True
    end
    object qrParameterHighLimit: TStringField
      FieldName = 'HighLimit'
    end
    object qrParameterLadisAnalyseNr: TIntegerField
      FieldName = 'LadisAnalyseNr'
    end
    object qrParametertestcode: TStringField
      DisplayWidth = 25
      FieldName = 'testcode'
      Size = 200
    end
    object qrParametercategoryDesc: TStringField
      DisplayWidth = 25
      FieldName = 'categoryDesc'
      Size = 200
    end
    object qrParametertest_id: TIntegerField
      FieldName = 'test_id'
    end
  end
  object qrDetail01: TADOQuery
    Connection = DataDB.MainCon
    CursorType = ctStatic
    Parameters = <
      item
        Name = 'FK_Master'
        Attributes = [paSigned]
        DataType = ftInteger
        Precision = 10
        Size = 4
        Value = Null
      end>
    SQL.Strings = (
      'select p.LadisSatz'
      '  from CSM_Detail d'
      '  join CSM_Parameter_LadisSatz P on p.ID = d.FK_Parameter'
      ' where d.FK_Master = :FK_Master'
      ''
      '')
    Left = 276
    Top = 32
  end
  object qrSatz: TADOQuery
    Connection = DataDB.MainCon
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      '-- Wird zur Laufzeit ge'#228'ndert'
      'select * from CSM_Parameter_LadisSatz')
    Left = 284
    Top = 160
  end
  object qrKonfig: TADOQuery
    Connection = DataDB.MainCon
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      'select * from csm_konfig')
    Left = 40
    Top = 200
  end
  object qrCopyMaster: TADOQuery
    Connection = DataDB.MainCon
    Parameters = <
      item
        Name = 'ID'
        DataType = ftInteger
        Value = Null
      end>
    SQL.Strings = (
      'insert into CSM_Master ('
      '       [Artikelnummer]'
      '      ,[ArtikelBez]'
      '      ,[Status]'
      '      ,[EingangAm]'
      '      ,[LadisPI]'
      '      ,[KundenNr]'
      '      ,[LadisAnalyseArt]'
      '      ,[ImportDatei]'
      '      ,[SampleCode]'
      ')'
      'SELECT'
      '       [Artikelnummer]'
      '      ,[ArtikelBez]'
      '      ,[Status]'
      '      ,getdate()'
      '      ,[LadisPI]'
      '      ,[KundenNr]'
      '      ,[LadisAnalyseArt]'
      '      ,[ImportDatei]'
      '      ,[SampleCode]'
      '  FROM [dbo].[CSM_Master]'
      '  where ID = :ID')
    Left = 200
    Top = 216
  end
  object ADOStoredProc1: TADOStoredProc
    Connection = DataDB.MainCon
    Parameters = <>
    Left = 112
    Top = 152
  end
end
