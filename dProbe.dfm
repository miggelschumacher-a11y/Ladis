object ProbeData: TProbeData
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 474
  Width = 1104
  object qrArbeit: TADOQuery
    Connection = Connection
    Parameters = <>
    Left = 56
    Top = 72
  end
  object prcD_ProbePruefauftragDuplikate: TADOStoredProc
    Connection = Connection
    ProcedureName = 'D_ProbePruefauftragDuplikate'
    Parameters = <>
    Left = 304
    Top = 120
  end
  object prcD_PruefDuplikate: TADOStoredProc
    Connection = Connection
    ProcedureName = 'D_PruefDuplikate'
    Parameters = <>
    Left = 304
    Top = 176
  end
  object prcD_ProbenDuplikate: TADOStoredProc
    Connection = Connection
    ProcedureName = 'D_ProbenDuplikate'
    Parameters = <>
    Left = 304
    Top = 64
  end
  object qrProbeDup: TADOQuery
    Connection = Connection
    Parameters = <
      item
        Name = 'AbPI'
        DataType = ftString
        Size = 10
        Value = Null
      end>
    Prepared = True
    SQL.Strings = (
      'select Rec_ID'
      '      ,PiNr'
      '   '#9'  ,PiDat'
      '  from Proben'
      'where PiNr = any ( select PiNr from Proben'
      '                    where PiNr > :AbPI'
      #9#9#9'  '#9'    group by PiNr having count(PiNr) > 1'
      #9#9#9'     )'
      'order by piNr')
    Left = 56
    Top = 136
  end
  object qrProbepruefAuftragDup: TADOQuery
    Connection = Connection
    Parameters = <
      item
        Name = 'AbPI'
        DataType = ftString
        Size = 10
        Value = Null
      end>
    Prepared = True
    SQL.Strings = (
      'select  ppa.rec_Id,'
      '        ppa.PiNr,'
      '        ppa.P_ulfd'
      #9#9'from Probe_Pruefauftrag ppa'
      'join ('
      #9#9'select PiNr,'
      #9#9'       P_Ulfd'
      #9'     from  Probe_Pruefauftrag'
      #9#9'where PiNr > :AbPI'
      #9#9'group by PiNr,P_Ulfd having count(PiNr) > 1'
      ') m on m.PiNr = ppa.PiNr'
      '   and m.P_ulfd = ppa.P_ulfd'
      '   order by ppa.PiNr, ppa.P_ulfd')
    Left = 56
    Top = 184
  end
  object qrPruefDup: TADOQuery
    Connection = Connection
    Parameters = <
      item
        Name = 'AbPI'
        DataType = ftString
        Size = 10
        Value = Null
      end>
    Prepared = True
    SQL.Strings = (
      'select pr.rec_Id,'
      '       pr.PiNr,'
      '       pr.ulfd'
      ' from  Pruef pr'
      'join ('
      '       select PiNr,'
      #9'          Ulfd'
      #9'    from  Pruef'
      '       where PiNr > :AbPI'
      '       group by PiNr,Ulfd having count(PiNr) > 1'
      '     )'
      #9' m on m.PiNr = pr.PiNr'
      '      and m.ulfd = pr.ulfd'
      'order by pr.PiNr,'
      '         pr.ulfd'
      '')
    Left = 56
    Top = 240
  end
  object Connection: TADOConnection
    LoginPrompt = False
    BeforeConnect = ConnectionBeforeConnect
    Left = 56
    Top = 16
  end
  object prcIU_SafePA: TADOStoredProc
    Connection = Connection
    ProcedureName = 'IU_SafePA'
    Parameters = <>
    Left = 304
    Top = 232
  end
  object prcD_SafePA: TADOStoredProc
    Connection = Connection
    ProcedureName = 'D_SafePA'
    Parameters = <>
    Left = 304
    Top = 288
  end
  object qrPA_Master: TADOQuery
    Connection = Connection
    Parameters = <>
    Left = 56
    Top = 288
  end
  object prcIU_SafePAPIAnalyse: TADOStoredProc
    Connection = Connection
    ProcedureName = 'IU_SafePAPIAnalyse'
    Parameters = <>
    Left = 600
    Top = 224
  end
  object prcD_SafePAPIAnalyse: TADOStoredProc
    Connection = Connection
    ProcedureName = 'D_SafePAPIAnalyse_V'
    Parameters = <>
    Left = 600
    Top = 280
  end
  object prcD_Safe_PA_KundeNr: TADOStoredProc
    Connection = Connection
    ProcedureName = 'D_Safe_PA_KundeNr'
    Parameters = <>
    Left = 408
    Top = 232
  end
  object prcD_SafePAPIAnalyse_PKPAU: TADOStoredProc
    Connection = Connection
    ProcedureName = 'D_SafePAPIAnalyse_PKPAU'
    Parameters = <>
    Left = 816
    Top = 280
  end
  object qrPA_Detail: TADOQuery
    Connection = Connection
    Parameters = <>
    Left = 56
    Top = 344
  end
  object qrPruef: TADOQuery
    Connection = Connection
    Parameters = <>
    Left = 184
    Top = 16
  end
  object qrPA_MD: TADOQuery
    Connection = Connection
    Parameters = <>
    Left = 56
    Top = 400
  end
  object mtPA_Nachtragen: TClientDataSet
    Aggregates = <>
    IndexFieldNames = 'LfdNr'
    Params = <>
    OnNewRecord = mtPA_NachtragenNewRecord
    Left = 448
    Top = 24
    object mtPA_NachtragenLfdNr: TSmallintField
      FieldName = 'LfdNr'
    end
    object mtPA_NachtragenFaktuPA: TIntegerField
      FieldName = 'FaktuPA'
    end
    object mtPA_NachtragenFaktuPI: TStringField
      FieldName = 'FaktuPI'
      Size = 10
    end
    object mtPA_NachtragenPruefauftragPA: TIntegerField
      FieldName = 'PruefauftragPA'
    end
    object mtPA_NachtragenPruefPA: TIntegerField
      FieldName = 'PruefPA'
    end
    object mtPA_NachtragenRechNr: TIntegerField
      FieldName = 'RechNr'
    end
    object mtPA_NachtragenFaktuKundeNr: TIntegerField
      FieldName = 'FaktuKundeNr'
    end
  end
  object prcU_SafePA_RgNr: TADOStoredProc
    Connection = Connection
    ProcedureName = 'U_SafePA_RgNr'
    Parameters = <>
    Left = 600
    Top = 344
  end
  object mtPA: TClientDataSet
    Active = True
    Aggregates = <>
    IndexFieldNames = 'PA'
    Params = <>
    Left = 544
    Top = 24
    Data = {
      250000009619E0BD010000001800000001000000000003000000250002504104
      000100000000000000}
    object mtPAPA: TIntegerField
      FieldName = 'PA'
    end
  end
  object mtProbenAnalyse: TClientDataSet
    Active = True
    Aggregates = <>
    IndexFieldNames = 'PI'
    Params = <>
    Left = 640
    Top = 24
    Data = {
      7F0000009619E0BD0100000018000000060000000000030000007F0002504908
      0001000000000009416E616C7973654E72040001000000000002504208000100
      000000000B416E616C7973656E616D6501004900000001000557494454480200
      0200320002504104000100000000000956657273696F6E4E7202000100000000
      000000}
    object mtProbenAnalysePI: TLargeintField
      FieldName = 'PI'
    end
    object mtProbenAnalyseAnalyseNr: TIntegerField
      FieldName = 'AnalyseNr'
    end
    object mtProbenAnalysePB: TLargeintField
      FieldName = 'PB'
    end
    object mtProbenAnalyseAnalysename: TStringField
      FieldName = 'Analysename'
      Size = 50
    end
    object mtProbenAnalysePA: TIntegerField
      FieldName = 'PA'
    end
    object mtProbenAnalyseVersionNr: TSmallintField
      FieldName = 'VersionNr'
    end
    object mtProbenAnalysePBmitVersionsNr: TStringField
      FieldKind = fkCalculated
      FieldName = 'PBmitVersionsNr'
      Size = 12
      Calculated = True
    end
  end
  object qrPA: TADOQuery
    Parameters = <>
    SQL.Strings = (
      '// Wird zur Laufzeit gesetzt')
    Left = 736
    Top = 24
  end
end
