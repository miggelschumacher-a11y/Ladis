object SyncData: TSyncData
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 226
  Width = 349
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
      '// Wird zur Laufzeit ge'#228'ndert'
      'select Rec_ID'
      '      ,DatumZeitE'
      '      ,DatumZeitL'
      '      ,PbNr'
      '      ,PbKorrNr'
      '      ,PaNr'
      '      ,PiNr'
      '      ,P_ULfd'
      '      ,Art'
      '      ,KundenNummer'
      '      ,LaborLeiter'
      '      ,PBWesen'
      '      ,Status'
      '      ,Genehmigt_Wer'
      '      ,Genehmigt_Dat'
      '      ,Kommentare'
      '      ,TerminDatum'
      '      ,ImPortalGeaendert'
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
        Value = Null
      end
      item
        Name = '@DruckKz'
        Attributes = [paNullable]
        DataType = ftBCD
        Precision = 6
        Value = Null
      end
      item
        Name = '@OnHold'
        Attributes = [paNullable]
        DataType = ftBCD
        Precision = 6
        Value = Null
      end
      item
        Name = '@Nachmuster'
        Attributes = [paNullable]
        DataType = ftBCD
        Precision = 6
        Value = Null
      end
      item
        Name = '@SPBVers'
        Attributes = [paNullable]
        DataType = ftBCD
        Precision = 6
        Value = Null
      end
      item
        Name = '@SPB_PAs'
        Attributes = [paNullable]
        DataType = ftWideString
        Size = 120
        Value = Null
      end
      item
        Name = '@SPB_Dat'
        Attributes = [paNullable]
        DataType = ftWideString
        Size = 10
        Value = Null
      end
      item
        Name = '@SPB_Beurteilung'
        Attributes = [paNullable]
        DataType = ftWideString
        Size = 2000
        Value = Null
      end
      item
        Name = '@ReciD'
        Attributes = [paNullable]
        DataType = ftInteger
        Direction = pdInputOutput
        Precision = 10
        Value = Null
      end>
    Left = 40
    Top = 88
  end
  object prcU_wpbverlauf_Genehmigung: TADOStoredProc
    Connection = DB
    ProcedureName = 'prcU_wpbverlauf_Genehmigung'
    Parameters = <
      item
        Name = '@PiNr'
        Attributes = [paNullable]
        DataType = ftWideString
        Size = 10
        Value = Null
      end
      item
        Name = '@P_Ulfd'
        Attributes = [paNullable]
        DataType = ftBCD
        Precision = 6
        Value = Null
      end
      item
        Name = '@Status'
        Attributes = [paNullable]
        DataType = ftBCD
        Precision = 1
        Value = Null
      end
      item
        Name = '@Genehmigt_Wer'
        Attributes = [paNullable]
        DataType = ftBCD
        Precision = 6
        Value = Null
      end
      item
        Name = '@Genehmigt_Dat'
        Attributes = [paNullable]
        DataType = ftString
        Size = 30
        Value = Null
      end
      item
        Name = '@ImPortalGeaendert'
        DataType = ftInteger
        Value = Null
      end>
    Prepared = True
    Left = 208
    Top = 88
  end
end
