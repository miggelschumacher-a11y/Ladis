object VersandData: TVersandData
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 264
  Width = 293
  object mtVersandDtl: TClientDataSet
    Aggregates = <>
    FilterOptions = [foCaseInsensitive]
    FieldDefs = <
      item
        Name = 'MasterRef'
        DataType = ftInteger
      end
      item
        Name = 'PI'
        DataType = ftLargeint
      end
      item
        Name = 'Ulfd'
        DataType = ftSmallint
      end
      item
        Name = 'PbDat'
        DataType = ftDateTime
      end
      item
        Name = 'AnalyseNr'
        DataType = ftInteger
      end
      item
        Name = 'AnalyseName'
        DataType = ftString
        Size = 50
      end
      item
        Name = 'KundeNr'
        DataType = ftInteger
      end
      item
        Name = 'KundeName'
        DataType = ftString
        Size = 50
      end
      item
        Name = 'Status'
        DataType = ftSmallint
      end
      item
        Name = 'PB'
        DataType = ftLargeint
      end
      item
        Name = 'Ok'
        DataType = ftSmallint
      end
      item
        Name = 'EineEmail'
        DataType = ftSmallint
      end
      item
        Name = 'PbVersion'
        DataType = ftString
        Size = 5
      end
      item
        Name = 'ID'
        Attributes = [faReadonly]
        DataType = ftAutoInc
      end
      item
        Name = 'PbMitVersion'
        DataType = ftString
        Size = 15
      end
      item
        Name = 'Datei'
        DataType = ftString
        Size = 255
      end
      item
        Name = 'Bemerkung'
        DataType = ftBlob
      end
      item
        Name = 'BemerkungPbWesen'
        DataType = ftBlob
      end
      item
        Name = 'MitarbeiterNr'
        DataType = ftInteger
      end
      item
        Name = 'Vorname'
        DataType = ftString
        Size = 50
      end
      item
        Name = 'Nachname'
        DataType = ftString
        Size = 50
      end
      item
        Name = 'Genehmigt'
        DataType = ftSmallint
      end
      item
        Name = 'GenehmigtImg'
        DataType = ftBlob
      end
      item
        Name = 'PortalBemerkung'
        DataType = ftMemo
      end
      item
        Name = 'Termin'
        DataType = ftDateTime
      end
      item
        Name = 'MinTermin'
        DataType = ftDateTime
      end>
    IndexDefs = <
      item
        Name = 'DEFAULT_ORDER'
      end
      item
        Name = 'CHANGEINDEX'
      end>
    IndexFieldNames = 'MasterRef'
    MasterFields = 'ID'
    MasterSource = scrVersandDatei
    PacketRecords = 0
    Params = <>
    StoreDefs = True
    OnCalcFields = mtVersandDtlCalcFields
    Left = 48
    Top = 96
    object mtVersandDtlMasterRef: TIntegerField
      FieldName = 'MasterRef'
    end
    object mtVersandDtlPI: TLargeintField
      FieldName = 'PI'
    end
    object mtVersandDtlUlfd: TSmallintField
      FieldName = 'Ulfd'
    end
    object mtVersandDtlPbDat: TDateTimeField
      FieldName = 'PbDat'
    end
    object mtVersandDtlAnalyseNr: TIntegerField
      FieldName = 'AnalyseNr'
    end
    object mtVersandDtlAnalyseName: TStringField
      FieldName = 'AnalyseName'
      Size = 50
    end
    object mtVersandDtlPB: TLargeintField
      FieldName = 'PB'
      OnGetText = mtVersandDtlPBGetText
    end
    object mtVersandDtlStatus: TSmallintField
      FieldName = 'Status'
    end
    object mtVersandDtlPbVersion: TStringField
      FieldName = 'PbVersion'
      Size = 5
    end
    object mtVersandDtlID: TAutoIncField
      FieldName = 'ID'
    end
    object mtVersandDtlPbMitVersion: TStringField
      FieldName = 'PbMitVersion'
      Size = 15
    end
    object mtVersandDtlKundeNr: TIntegerField
      FieldName = 'KundeNr'
    end
    object mtVersandDtlKundename: TStringField
      FieldName = 'Kundename'
      Size = 50
    end
    object mtVersandDtlDatei: TStringField
      FieldName = 'Datei'
      Size = 255
    end
    object mtVersandDtlBemerkung: TBlobField
      FieldName = 'Bemerkung'
    end
    object mtVersandDtlBemerkungTitel: TStringField
      FieldKind = fkCalculated
      FieldName = 'BemerkungTitel'
      Size = 50
      Calculated = True
    end
    object mtVersandDtlBemerkungPbWesen: TBlobField
      DisplayWidth = 30
      FieldName = 'BemerkungPbWesen'
    end
    object mtVersandDtlBemerkungPbWesenTitel: TStringField
      DisplayWidth = 30
      FieldKind = fkCalculated
      FieldName = 'BemerkungPbWesenTitel'
      Size = 50
      Calculated = True
    end
    object mtVersandDtlMitarbeiterNr: TIntegerField
      FieldName = 'MitarbeiterNr'
    end
    object mtVersandDtlVorname: TStringField
      FieldName = 'Vorname'
      Size = 50
    end
    object mtVersandDtlNachname: TStringField
      FieldName = 'Nachname'
      Size = 50
    end
    object mtVersandDtlGenehmigt: TSmallintField
      FieldName = 'Genehmigt'
    end
    object mtVersandDtlGenehmigtImg: TBlobField
      FieldName = 'GenehmigtImg'
    end
    object mtVersandDtlPortalBemerkung: TMemoField
      FieldName = 'PortalBemerkung'
      BlobType = ftMemo
    end
    object mtVersandDtlTermin: TDateTimeField
      FieldName = 'Termin'
    end
    object mtVersandDtlMinTermin: TDateTimeField
      FieldName = 'MinTermin'
    end
  end
  object scrVersandDatei: TJvDataSource
    DataSet = mtVersandMst
    Left = 136
    Top = 40
  end
  object mtVersandMst: TClientDataSet
    Aggregates = <>
    FilterOptions = [foCaseInsensitive]
    FieldDefs = <
      item
        Name = 'Datei'
        DataType = ftString
        Size = 300
      end
      item
        Name = 'ID'
        Attributes = [faReadonly]
        DataType = ftAutoInc
      end
      item
        Name = 'Ok'
        DataType = ftSmallint
      end
      item
        Name = 'Status'
        DataType = ftSmallint
      end
      item
        Name = 'EigeneEmail'
        DataType = ftSmallint
      end
      item
        Name = 'KundeNr'
        DataType = ftLongWord
      end
      item
        Name = 'KundeName'
        DataType = ftString
        Size = 200
      end
      item
        Name = 'AnzPB'
        DataType = ftInteger
      end
      item
        Name = 'DateiTyp'
        DataType = ftString
        Size = 5
      end
      item
        Name = 'VersandStatus'
        DataType = ftSmallint
      end
      item
        Name = 'NurDateiname'
        DataType = ftString
        Size = 150
      end
      item
        Name = 'Genehmigt'
        DataType = ftSmallint
      end
      item
        Name = 'NotizVorhanden'
        DataType = ftSmallint
      end
      item
        Name = 'AlleNotizen'
        DataType = ftBlob
      end
      item
        Name = 'Vereinbarungen'
        DataType = ftMemo
      end
      item
        Name = 'FormularTyp'
        DataType = ftSmallint
      end
      item
        Name = 'PI'
        DataType = ftLargeint
      end>
    IndexDefs = <>
    IndexFieldNames = 'PI'
    Params = <>
    StoreDefs = True
    AfterPost = mtVersandMstAfterPost
    BeforeDelete = mtVersandMstBeforeDelete
    OnNewRecord = mtVersandMstNewRecord
    Left = 48
    Top = 40
    object mtVersandMstDatei: TStringField
      FieldName = 'Datei'
      Size = 300
    end
    object mtVersandMstID: TAutoIncField
      FieldName = 'ID'
    end
    object mtVersandMstOk: TSmallintField
      FieldName = 'Ok'
      OnGetText = mtVersandMstKundeNrGetText
    end
    object mtVersandMstStatus: TSmallintField
      FieldName = 'Status'
    end
    object mtVersandMstKundeNr: TLongWordField
      FieldName = 'KundeNr'
    end
    object mtVersandMstKundeName: TStringField
      FieldName = 'KundeName'
      Size = 200
    end
    object mtVersandMstEigeneEmail: TSmallintField
      FieldName = 'EigeneEmail'
      OnGetText = mtVersandMstKundeNrGetText
    end
    object mtVersandMstAnzPB: TIntegerField
      FieldName = 'AnzPB'
    end
    object mtVersandMstDateiTyp: TStringField
      FieldName = 'DateiTyp'
      Size = 4
    end
    object mtVersandMstVersandstatus: TSmallintField
      FieldName = 'Versandstatus'
      OnGetText = mtVersandMstVersandstatusGetText
      OnSetText = mtVersandMstVersandstatusSetText
    end
    object mtVersandMstNurDateiname: TStringField
      FieldName = 'NurDateiname'
      Size = 150
    end
    object mtVersandMstGenehmigt: TSmallintField
      FieldName = 'Genehmigt'
      OnGetText = mtVersandMstGenehmigtGetText
    end
    object mtVersandMstNotizVorhanden: TSmallintField
      FieldName = 'NotizVorhanden'
      OnGetText = mtVersandMstGenehmigtGetText
    end
    object mtVersandMstAlleNotizen: TBlobField
      FieldName = 'AlleNotizen'
    end
    object mtVersandMstVereinbarungen: TMemoField
      FieldName = 'Vereinbarungen'
      BlobType = ftMemo
    end
    object mtVersandMstFormularTyp: TSmallintField
      FieldName = 'FormularTyp'
    end
    object mtVersandMstPI: TLargeintField
      FieldName = 'PI'
      Visible = False
    end
  end
  object srcVersandDtl: TJvDataSource
    DataSet = mtVersandDtl
    Left = 136
    Top = 96
  end
  object mtAbschluss: TClientDataSet
    PersistDataPacket.Data = {
      E50000009619E0BD010000001800000009000000000003000000E50002504201
      00490000000100055749445448020002000F000250490800010000000000074B
      756E64654E720400010000000000094B756E64654E616D650100490000000100
      0557494454480200020064000D4D697461726265697465724E72040001000000
      000007566F726E616D650100490000000100055749445448020002003200084E
      6163686E616D6501004900000001000557494454480200020032000653746174
      75730200010000000000084E7572446174656901004900000001000557494454
      480200020096000000}
    Active = True
    Aggregates = <>
    FieldDefs = <
      item
        Name = 'PB'
        DataType = ftString
        Size = 15
      end
      item
        Name = 'PI'
        DataType = ftLargeint
      end
      item
        Name = 'KundeNr'
        DataType = ftInteger
      end
      item
        Name = 'KundeName'
        DataType = ftString
        Size = 100
      end
      item
        Name = 'MitarbeiterNr'
        DataType = ftInteger
      end
      item
        Name = 'Vorname'
        DataType = ftString
        Size = 50
      end
      item
        Name = 'Nachname'
        DataType = ftString
        Size = 50
      end
      item
        Name = 'Status'
        DataType = ftSmallint
      end
      item
        Name = 'NurDatei'
        DataType = ftString
        Size = 150
      end>
    IndexDefs = <>
    IndexFieldNames = 'PB'
    Params = <>
    StoreDefs = True
    Left = 48
    Top = 152
    object mtAbschlussPI: TLargeintField
      FieldName = 'PI'
    end
    object mtAbschlussKundeNr: TIntegerField
      FieldName = 'KundeNr'
    end
    object mtAbschlussKundeName: TStringField
      FieldName = 'KundeName'
      Size = 100
    end
    object mtAbschlussMitarbeiterNr: TIntegerField
      FieldName = 'MitarbeiterNr'
    end
    object mtAbschlussVorname: TStringField
      FieldName = 'Vorname'
      Size = 50
    end
    object mtAbschlussNachname: TStringField
      FieldName = 'Nachname'
      Size = 50
    end
    object mtAbschlussStatus: TSmallintField
      FieldName = 'Status'
    end
    object mtAbschlussPB: TStringField
      FieldName = 'PB'
      Size = 15
    end
    object mtAbschlussNurDatei: TStringField
      FieldName = 'NurDatei'
      Size = 150
    end
  end
end
