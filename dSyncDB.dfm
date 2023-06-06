object SyncData: TSyncData
  OldCreateOrder = False
  OnDestroy = DataModuleDestroy
  Height = 363
  Width = 635
  object qrAuftraege: TADOQuery
    Connection = Connection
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
  object prc_IU_ProbenExtraFields: TADOStoredProc
    Connection = Connection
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
    Prepared = True
    Left = 96
    Top = 96
  end
  object prcD_wpbverlauf_Genehmigung: TADOStoredProc
    Connection = Connection
    ProcedureName = 'prcD_wpbverlauf_Genehmigung'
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
      end>
    Prepared = True
    Left = 304
    Top = 144
  end
  object prcIU_wpbverlauf: TADOStoredProc
    Connection = Connection
    ProcedureName = 'IU_prcIU_wpbverlauf'
    Parameters = <
      item
        Name = '@PiNr'
        Attributes = [paNullable]
        DataType = ftWideString
        Size = 10
        Value = Null
      end
      item
        Name = '@P_ULfd'
        Attributes = [paNullable]
        DataType = ftBCD
        Precision = 18
        Value = Null
      end
      item
        Name = '@Art'
        Attributes = [paNullable]
        DataType = ftBCD
        Precision = 18
        Value = Null
      end
      item
        Name = '@Status'
        Attributes = [paNullable]
        DataType = ftBCD
        Precision = 18
        Value = Null
      end
      item
        Name = '@AenderStatus'
        Attributes = [paNullable]
        DataType = ftWord
        Precision = 3
        Value = Null
      end
      item
        Name = '@DatumZeitE'
        Attributes = [paNullable]
        DataType = ftDateTime
        Value = Null
      end
      item
        Name = '@DatumZeitL'
        Attributes = [paNullable]
        DataType = ftDateTime
        Value = Null
      end
      item
        Name = '@PbNr'
        Attributes = [paNullable]
        DataType = ftWideString
        Size = 10
        Value = Null
      end
      item
        Name = '@PbKorrNr'
        Attributes = [paNullable]
        DataType = ftBCD
        Precision = 18
        Value = Null
      end
      item
        Name = '@PaNr'
        Attributes = [paNullable]
        DataType = ftBCD
        Precision = 18
        Value = Null
      end
      item
        Name = '@KundenNummer'
        Attributes = [paNullable]
        DataType = ftBCD
        Precision = 18
        Value = Null
      end
      item
        Name = '@LaborLeiter'
        Attributes = [paNullable]
        DataType = ftBCD
        Precision = 18
        Value = Null
      end
      item
        Name = '@PBWesen'
        Attributes = [paNullable]
        DataType = ftBCD
        Precision = 18
        Value = Null
      end
      item
        Name = '@Genehmigt_Wer'
        Attributes = [paNullable]
        DataType = ftBCD
        Precision = 18
        Value = Null
      end
      item
        Name = '@Genehmigt_Dat'
        Attributes = [paNullable]
        DataType = ftDateTime
        Value = Null
      end
      item
        Name = '@Kommentare'
        Attributes = [paNullable]
        DataType = ftString
        Size = 2147483647
        Value = Null
      end
      item
        Name = '@TerminDatum'
        Attributes = [paNullable]
        DataType = ftDateTime
        Value = Null
      end
      item
        Name = '@ID'
        Attributes = [paNullable]
        DataType = ftInteger
        Direction = pdInputOutput
        Precision = 10
        Value = Null
      end>
    Prepared = True
    Left = 304
    Top = 200
  end
  object prcU_wpbverlauf_Genehmigung: TADOStoredProc
    Connection = Connection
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
        DataType = ftWideString
        Size = 30
        Value = Null
      end
      item
        Name = '@AenderStatus'
        Attributes = [paNullable]
        DataType = ftInteger
        Precision = 10
        Value = Null
      end
      item
        Name = '@PbKorrNr'
        Attributes = [paNullable]
        DataType = ftBCD
        Precision = 6
        Value = Null
      end
      item
        Name = '@PbNr'
        Attributes = [paNullable]
        DataType = ftBCD
        Precision = 6
        Value = Null
      end
      item
        Name = '@RecID'
        Attributes = [paNullable]
        DataType = ftBCD
        Precision = 20
        Value = Null
      end>
    Prepared = True
    Left = 304
    Top = 88
  end
  object prc_D_ProbenExtraFields: TADOStoredProc
    Connection = Connection
    ProcedureName = 'D_ProbenExtraFields'
    Parameters = <>
    Prepared = True
    Left = 96
    Top = 152
  end
  object Connection: TADOConnection
    ConnectionString = 
      'Provider=SQLOLEDB.1;Password=Winter2015!;Persist Security Info=T' +
      'rue;User ID=ladis;Initial Catalog=Test_Ladis;Data Source=EDEUBRE' +
      'APP003\SQLBRE03;Use Procedure for Prepare=1;Auto Translate=True;' +
      'Packet Size=4096;Workstation ID=ESEBREPC041;Use Encryption for D' +
      'ata=False;Tag with column collation when possible=False'
    IsolationLevel = ilReadCommitted
    LoginPrompt = False
    Provider = 'SQLOLEDB.1'
    BeforeConnect = ConnectionBeforeConnect
    Left = 304
    Top = 16
  end
end
