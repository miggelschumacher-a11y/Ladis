object ProbeData: TProbeData
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 671
  Width = 1267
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
    Left = 592
    Top = 88
  end
  object prcD_SafePAPIAnalyse: TADOStoredProc
    Connection = Connection
    ProcedureName = 'D_SafePAPIAnalyse_V'
    Parameters = <>
    Left = 592
    Top = 144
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
    Left = 733
    Top = 216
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
    Left = 176
    Top = 112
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
    Left = 592
    Top = 208
  end
  object mtProbenAnalyse: TClientDataSet
    Aggregates = <>
    IndexFieldNames = 'PA;PI;Ulfd'
    MasterFields = 'PA'
    PacketRecords = 0
    Params = <>
    Left = 560
    Top = 24
    object mtProbenAnalyseAnalyseNr: TIntegerField
      FieldName = 'AnalyseNr'
    end
    object mtProbenAnalyseAnalysename: TStringField
      FieldName = 'Analysename'
      Size = 50
    end
    object mtProbenAnalyseUlfd: TIntegerField
      FieldName = 'Ulfd'
    end
    object mtProbenAnalysePA: TIntegerField
      FieldName = 'PA'
      Visible = False
    end
    object mtProbenAnalyseVersionNr: TSmallintField
      FieldName = 'VersionNr'
    end
    object mtProbenAnalyseInfo: TMemoField
      FieldName = 'Info'
      Visible = False
      BlobType = ftMemo
    end
    object mtProbenAnalysePAausPruef: TIntegerField
      FieldName = 'PAausPruef'
    end
    object mtProbenAnalyseSelect: TSmallintField
      FieldName = 'Select'
      OnGetText = mtPASelectGetText
    end
    object mtProbenAnalysePAausFaktu: TIntegerField
      FieldName = 'PAausFaktu'
    end
    object mtProbenAnalyseNeuePA: TIntegerField
      FieldName = 'NeuePA'
    end
    object mtProbenAnalyseExists: TSmallintField
      FieldName = 'Exists'
      OnGetText = mtPASelectGetText
    end
    object mtProbenAnalysePI: TLargeintField
      FieldName = 'PI'
    end
    object mtProbenAnalyseFaktuPiDatum: TDateTimeField
      FieldName = 'FaktuPiDatum'
      OnGetText = mtProbenAnalyseFaktuPiDatumGetText
    end
    object mtProbenAnalyseFaktuPaDatum: TDateTimeField
      FieldName = 'FaktuPaDatum'
      OnGetText = mtProbenAnalyseFaktuPiDatumGetText
    end
    object mtProbenAnalysePruefPIdatum: TDateTimeField
      FieldName = 'PruefPIdatum'
      OnGetText = mtProbenAnalyseFaktuPiDatumGetText
    end
    object mtProbenAnalysePruefPBdatum: TDateTimeField
      FieldName = 'PruefPBdatum'
      OnGetText = mtProbenAnalyseFaktuPiDatumGetText
    end
    object mtProbenAnalyseProbePIdatum: TDateTimeField
      FieldName = 'ProbePIdatum'
      OnGetText = mtProbenAnalyseFaktuPiDatumGetText
    end
    object mtProbenAnalyseFaktuDatum: TDateTimeField
      FieldName = 'FaktuDatum'
      OnGetText = mtProbenAnalyseFaktuPiDatumGetText
    end
    object mtProbenAnalysePB: TLargeintField
      FieldName = 'PB'
    end
    object mtProbenAnalysePBmitVersionsNr: TStringField
      FieldName = 'PBmitVersionsNr'
      Size = 12
    end
  end
  object qrPA: TADOQuery
    Parameters = <>
    SQL.Strings = (
      '// Wird zur Laufzeit gesetzt')
    Left = 656
    Top = 24
  end
  object prcIU_ProbenAnalyse: TADOStoredProc
    Connection = Connection
    ProcedureName = 'IU_ProbenAnalyse'
    Parameters = <>
    Left = 327
    Top = 392
  end
  object qrProbenAnalyse: TADOQuery
    Connection = Connection
    Parameters = <>
    Left = 216
    Top = 392
  end
  object prcD_ProbenAnalyse: TADOStoredProc
    Connection = Connection
    ProcedureName = 'D_ProbenAnalyse'
    Parameters = <>
    Left = 446
    Top = 392
  end
  object prcInc_SafePA_Version: TADOStoredProc
    Connection = Connection
    ProcedureName = 'Inc_SafePA_Version'
    Parameters = <>
    Left = 733
    Top = 264
  end
  object qrMaxVersion: TADOQuery
    Connection = Connection
    Parameters = <
      item
        Name = 'PA'
        Size = -1
        Value = Null
      end>
    SQL.Strings = (
      
        'select Max(PAVersion) as MaxVersion from SafePA_MasterDetail_V w' +
        'here PaNr = :PA;')
    Left = 725
    Top = 24
  end
  object prcIU_Honeytrace: TADOStoredProc
    Connection = Connection
    ProcedureName = 'IU_Honeytrace'
    Parameters = <>
    Left = 327
    Top = 448
  end
  object prcU_HoneytraceAktiv: TADOStoredProc
    Connection = Connection
    ProcedureName = 'U_HoneytraceAktiv'
    Parameters = <>
    Left = 446
    Top = 448
  end
  object qrHoneytrace: TADOQuery
    Connection = Connection
    Parameters = <>
    Left = 216
    Top = 452
  end
  object qrProbeEx: TJvADOQuery
    Connection = Connection
    Parameters = <>
    DialogOptions.FormStyle = fsNormal
    Left = 480
    Top = 88
  end
  object prcIU_ProbeEX: TADOStoredProc
    Connection = Connection
    ProcedureName = 'IU_ProbeEX'
    Parameters = <>
    Left = 480
    Top = 136
  end
  object prcD_ProbeEx: TADOStoredProc
    Connection = Connection
    ProcedureName = 'D_ProbeEx'
    Parameters = <>
    Left = 480
    Top = 192
  end
  object prcD_SafePAPIAnalyse_PI_Ulfd: TADOStoredProc
    Connection = Connection
    ProcedureName = 'D_SafePAPIAnalyse_PI_Ulfd'
    Parameters = <>
    Left = 733
    Top = 168
  end
  object qrFehlendeInSafePA: TADOQuery
    Connection = Connection
    Parameters = <
      item
        Name = 'VonPI'
        DataType = ftString
        Size = -1
        Value = Null
      end>
    SQL.Strings = (
      
        '-- Vorhandene Datens'#228'tze in probenanalyse - Nicht vorhandene in ' +
        'SafePA_V'
      'SELECT DISTINCT'
      #9'Pa as PaNr,'
      #9'KundeNr'
      'FROM dbo.probenanalyse'
      'WHERE PI >= :VonPI'
      '  and PA > 0'
      '  and KundeNr > 0'
      'EXCEPT'
      '-- Nicht vorhandene Datens'#228'tze in SafePA_V'
      'SELECT distinct'
      #9'PANr,'
      #9'Kundennummer'
      'FROM dbo.SafePA_V'
      'where isActive = 1')
    Left = 732
    Top = 78
  end
  object qrFehlendeInSafePAPIAnalyse: TADOQuery
    Connection = Connection
    Parameters = <
      item
        Name = 'VonPI1'
        Size = -1
        Value = Null
      end
      item
        Name = 'VonPI2'
        Size = -1
        Value = Null
      end>
    SQL.Strings = (
      
        '-- Vorhanden in probenanalyse und Probe -- Nnicht vorhanden in S' +
        'afePA_MasterDetail_V'
      'Select a.*, px.PruefauftragGedrucktAm from'
      '(SELECT'
      '  '#9' pp.Pa'
      #9', pp.PI'
      #9', pp.ULfd'
      #9', pp.Art'
      #9', KundeNr'
      'FROM dbo.probenanalyse pp'
      'WHERE pp.PI >= :VonPI1'
      '    and PA > 0'
      #9'and KundeNr > 0'
      #9'AND pp.Pa IN (SELECT spv.PANr FROM dbo.SafePA_V spv)'
      'EXCEPT'
      '-- Nicht vorhandene Datens'#228'tze in SafePAPIAnalyse'
      'SELECT'
      #9'  PANr'
      #9', PINr'
      #9', Ulfd'
      #9', Analyseart'
      #9', Kundennummer'
      'FROM dbo.SafePA_MasterDetail_V'
      'WHERE PINr >= :VonPI2'
      '  and isActive = 1'
      ') a'
      'left join ProbeEx Px on Px.PI = a.PI')
    Left = 733
    Top = 124
  end
  object qrProbePruefauftrag: TADOQuery
    Connection = Connection
    Parameters = <>
    Left = 176
    Top = 64
  end
  object qrProbe: TADOQuery
    Connection = Connection
    Parameters = <>
    Left = 176
    Top = 16
  end
  object IU_ProbePruefauftrag: TADOStoredProc
    Connection = Connection
    ProcedureName = 'prcImportLABPruefAuftrag'
    Parameters = <>
    Left = 733
    Top = 320
  end
  object prcTagesStatistik: TADOStoredProc
    Connection = Connection
    ProcedureName = 'prcTagesStatistik'
    Parameters = <>
    Left = 885
    Top = 32
  end
  object qrTagesStatistik: TADOQuery
    Connection = Connection
    Parameters = <>
    Left = 901
    Top = 96
  end
  object prcD_Probe: TADOStoredProc
    Connection = Connection
    ProcedureName = 'D_Probe'
    Parameters = <>
    Left = 1101
    Top = 40
  end
  object qrProbePruefauftrag_Exc_ProbeEx: TADOQuery
    Connection = Connection
    Parameters = <
      item
        Name = 'Datum'
        Size = -1
        Value = Null
      end>
    SQL.Strings = (
      'select distinct PiNr'
      '    from probe_pruefauftrag'
      #9'where PI_Dat > cast(:Datum as date)'
      #9'except'
      #9'select Pi'
      '    from probeEx'
      ''
      '')
    Left = 732
    Top = 374
  end
  object qrPAnichtGedruckt: TADOQuery
    Connection = Connection
    Parameters = <
      item
        Name = 'VonPI'
        Size = -1
        Value = Null
      end>
    SQL.Strings = (
      'select x.PI, pan.PA'
      'from ProbeEx x'
      'join ProbenAnalyse pan on pan.pi = x.pi'
      'where x.PI >= :VonPI'
      'and x.PruefauftragGedrucktAm is null'
      'and pan.PA > 0'
      'and pan.KundeNr > 10'
      'group by pan.PA, x.PI')
    Left = 901
    Top = 216
  end
  object qrProbenAnalyseMinTermin: TADOQuery
    Connection = Connection
    Parameters = <
      item
        Name = 'PI'
        Size = -1
        Value = Null
      end>
    SQL.Strings = (
      
        'select Min(Termindat) MinTermin from probe_pruefauftrag where PI' +
        'Nr = :PI;')
    Left = 901
    Top = 272
  end
  object prcSetProbeExPruefauftragGedrucktAm: TADOStoredProc
    Connection = Connection
    ProcedureName = 'Set_ProbeEx_PruefauftragGedrucktAm'
    Parameters = <>
    Left = 934
    Top = 338
  end
  object prcU_ProbenAnalyseKundeNr: TADOStoredProc
    Connection = Connection
    ProcedureName = 'U_ProbenAnalyseKundeNr'
    Parameters = <>
    Left = 941
    Top = 408
  end
  object qrAllePIs: TADOQuery
    Connection = Connection
    Parameters = <
      item
        Name = 'VonPI'
        Size = -1
        Value = Null
      end
      item
        Name = 'BisPI'
        Size = -1
        Value = Null
      end>
    SQL.Strings = (
      'select PI from'
      '(select PI from ProbeEx'
      'union'
      'select distinct PI from ProbenAnalyse_V'
      'union'
      'select distinct PINr from Proben'
      'union'
      'select distinct PINr from Probe_Pruefauftrag'
      'union'
      'select distinct PINr from Pruef) AllePI'
      
        '-- Einige PI sind aus Ladis-Daten importiert und k'#246'nnen Werte '#252'b' +
        'er das aktuelle Tagesdatum hinaus haben.'
      '-- Daher die Begrenzung "BisPI".'
      'where PI between :VonPI and :BisPI')
    Left = 733
    Top = 440
  end
  object qrAlleProbenAnalysen: TADOQuery
    Connection = Connection
    Parameters = <
      item
        Name = 'VonPI'
        Size = -1
        Value = Null
      end
      item
        Name = 'BisPI'
        Size = -1
        Value = Null
      end>
    SQL.Strings = (
      'select PI, Ulfd from'
      '('
      'select distinct PI, ulfd from ProbenAnalyse_V'
      '-- union'
      '-- select distinct PINr, ULfd from Probe_Pruefauftrag'
      '-- union'
      '-- select distinct PINr, ULfd from Pruef'
      ') AlleProbenAnalysen'
      
        '-- Einige PI sind aus Ladis-Daten importiert und k'#246'nnen Werte '#252'b' +
        'er das aktuelle Tagesdatum hinaus haben.'
      '-- Daher die Begrenzung "BisPI".'
      'where PI between :VonPI and :BisPI'
      'and Ulfd between 1 and 30')
    Left = 733
    Top = 496
  end
  object qrSafePA_FixPara: TADOQuery
    Connection = Connection
    Parameters = <>
    Left = 1181
    Top = 472
  end
  object prcD_SafePA_FixPara: TADOStoredProc
    Connection = Connection
    ProcedureName = 'D_SafePA_FixPara_V'
    Parameters = <>
    Left = 1069
    Top = 472
  end
  object prcIU_SafePA_FixPara: TADOStoredProc
    Connection = Connection
    ProcedureName = 'IU_SafePAFixPara'
    Parameters = <
      item
        Name = '@SafePAFixPara_ID'
        Attributes = [paNullable]
        DataType = ftInteger
        Value = 0
      end
      item
        Name = '@SafePAPIAnalyseID'
        DataType = ftInteger
        Value = 0
      end
      item
        Name = '@ParaNummer'
        DataType = ftInteger
        Value = 0
      end
      item
        Name = '@ListenNr'
        DataType = ftInteger
        Value = 0
      end
      item
        Name = '@ReturnID'
        DataType = ftInteger
        Direction = pdOutput
        Value = 0
      end>
    Prepared = True
    Left = 941
    Top = 472
  end
  object prcU_ProbenAnalyseAbschluss: TADOStoredProc
    Connection = Connection
    ProcedureName = 'U_ProbenAnalyseAbschluss'
    Parameters = <>
    Prepared = True
    Left = 328
    Top = 512
  end
  object prcIU_Proben: TADOStoredProc
    Connection = Connection
    ProcedureName = 'IU_Proben'
    Parameters = <>
    Left = 1021
    Top = 40
  end
  object qrDoppeltPruef: TADOQuery
    Connection = Connection
    Parameters = <
      item
        Name = 'PI'
        DataType = ftWideString
        Size = -1
        Value = Null
      end
      item
        Name = 'Ulfd'
        DataType = ftInteger
        Size = -1
        Value = Null
      end>
    SQL.Strings = (
      'SELECT '#9'   p.Rec_ID'
      #9'  ,p.Analyseart'
      #9' , p.PbDat'
      #9' , p.PbLfd'
      'FROM dbo.pruef p'
      'INNER JOIN ('
      '    SELECT PiNr, ULfd'
      '    FROM dbo.pruef'
      '    GROUP BY PiNr, ULfd'
      '    HAVING COUNT(*) > 1'
      ') d ON d.PiNr = p.PiNr'
      '   AND d.ULfd = p.ULfd'
      'where p.PiNr = :PI'
      'and p.Ulfd = :Ulfd'
      'ORDER BY p.PiNr, p.ULfd;')
    Left = 1104
    Top = 112
  end
end
