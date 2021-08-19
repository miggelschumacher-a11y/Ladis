object ProbeData: TProbeData
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 264
  Width = 293
  object mtVersandDtl: TClientDataSet
    Active = True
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
    Left = 48
    Top = 96
    Data = {
      740100009619E0BD01000000180000000F0000000000030000007401094D6173
      7465725265660400010000000000025049080001000000000004556C66640200
      010000000000055062446174080008000000000009416E616C7973654E720400
      0100000000000B416E616C7973654E616D650100490000000100055749445448
      020002003200074B756E64654E720400010000000000094B756E64654E616D65
      0100490000000100055749445448020002003200065374617475730200010000
      0000000250420800010000000000024F6B02000100000000000945696E65456D
      61696C020001000000000009506256657273696F6E0100490000000100055749
      4454480200020005000249440400010002000100075355425459504502004900
      08004175746F696E63000C50624D697456657273696F6E010049000000010005
      5749445448020002000F0002000C4155544F494E4356414C5545040001000100
      00000D44454641554C545F4F524445520200820000000000}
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
  end
  object scrVersandDatei: TJvDataSource
    DataSet = mtVersandMst
    Left = 136
    Top = 40
  end
  object mtVersandMst: TClientDataSet
    Active = True
    Aggregates = <>
    FilterOptions = [foCaseInsensitive]
    FieldDefs = <
      item
        Name = 'Datei'
        DataType = ftString
        Size = 50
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
        Size = 20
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
      end>
    IndexDefs = <>
    IndexFieldNames = 'KundeName'
    Params = <>
    StoreDefs = True
    BeforeDelete = mtVersandMstBeforeDelete
    OnNewRecord = mtVersandMstNewRecord
    Left = 48
    Top = 40
    Data = {
      070100009619E0BD01000000180000000A000000000003000000070105446174
      6569010049000000010005574944544802000200320002494404000100020001
      0007535542545950450200490008004175746F696E6300024F6B020001000000
      00000653746174757302000100000000000B456967656E65456D61696C020001
      0000000000074B756E64654E720400020000000000094B756E64654E616D6501
      0049000000010005574944544802000200140005416E7A504204000100000000
      0008446174656954797001004900000001000557494454480200020005000D56
      657273616E64537461747573020001000000000001000C4155544F494E435641
      4C55450400010001000000}
    object mtVersandMstDatei: TStringField
      FieldName = 'Datei'
      Size = 50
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
  end
  object srcVersandDtl: TJvDataSource
    DataSet = mtVersandDtl
    Left = 136
    Top = 96
  end
end
