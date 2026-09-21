object PerformanceInfoData: TPerformanceInfoData
  Height = 458
  Width = 665
  object qrArbeit: TADOQuery
    Connection = Connection
    Parameters = <>
    Left = 96
    Top = 80
  end
  object qrPI: TADOQuery
    Connection = Connection
    Parameters = <
      item
        Name = 'PI'
        DataType = ftInteger
        Size = -1
        Value = Null
      end
      item
        Name = 'Geloescht'
        Size = -1
        Value = Null
      end>
    Prepared = True
    SQL.Strings = (
      'Wird zur Laufzeit gesetzt'
      'select * from PerformanceInfo_V'
      'where PI = :PI'
      'and Geloescht = :Geloescht')
    Left = 224
    Top = 24
  end
  object qrInfoSatz: TADOQuery
    Connection = Connection
    Parameters = <
      item
        Name = 'PI'
        Size = -1
        Value = Null
      end
      item
        Name = 'AnalyseNr'
        Size = -1
        Value = Null
      end
      item
        Name = 'ULfdNr'
        Size = -1
        Value = Null
      end>
    Prepared = True
    SQL.Strings = (
      'select'
      '  ID'
      ' ,Datum'
      ' ,PI'
      ' ,AnalyseNr'
      ' ,ULfdnr'
      ' ,Status'
      ' ,AbschlussDatum'
      ' ,AbschlussZeitpunkt'
      ' ,ErstellZeitpunktPB'
      ' ,DruckZeitpunktPBS'
      ' FROM PerformanceInfo_V'
      ' where PI = :PI'
      ' and AnalyseNr = :AnalyseNr'
      ' and ULfdNr = :ULfdNr')
    Left = 224
    Top = 80
  end
  object qrSuch: TADOQuery
    Connection = Connection
    Parameters = <>
    SQL.Strings = (
      'Wird zur Laufzeit gesetzt')
    Left = 96
    Top = 152
  end
  object prcIU: TADOStoredProc
    Connection = Connection
    ProcedureName = 'prcIU_PerformanceInfo'
    Parameters = <>
    Prepared = True
    Left = 224
    Top = 152
  end
  object qrBrow: TADOQuery
    Connection = Connection
    Parameters = <>
    Left = 96
    Top = 216
  end
  object prcD_PerformanceInfo_PI: TADOStoredProc
    Connection = Connection
    ProcedureName = 'D_PerformanceInfo_PI'
    Parameters = <>
    Left = 224
    Top = 216
  end
  object prcU_PA_PerformanceInfo: TADOStoredProc
    Connection = Connection
    ProcedureName = 'U_PA_PerformanceInfo'
    Parameters = <>
    Left = 368
    Top = 32
  end
  object Connection: TADOConnection
    LoginPrompt = False
    BeforeConnect = ConnectionBeforeConnect
    Left = 96
    Top = 24
  end
  object prcI_DeletedPerformanceInfo: TADOStoredProc
    Connection = Connection
    ProcedureName = 'I_DeletedPerformanceInfo'
    Parameters = <>
    Left = 368
    Top = 96
  end
  object prcS_FehlendeInPerformanceInfo: TADOStoredProc
    Connection = Connection
    ProcedureName = 'S_FehlendeInPerformanceInfo'
    Parameters = <>
    Left = 368
    Top = 160
  end
  object qrHistory: TADOQuery
    Connection = Connection
    Parameters = <>
    Left = 96
    Top = 280
  end
  object qrDelete: TADOQuery
    Connection = Connection
    Parameters = <>
    Left = 96
    Top = 344
  end
  object qrPI_DruckPBS: TADOQuery
    Connection = Connection
    Parameters = <
      item
        Name = 'Pi'
        Size = -1
        Value = Null
      end>
    SQL.Strings = (
      'select id from performanceInfo_V'
      'where Pi = :Pi'
      'and DruckZeitpunktPBS is null')
    Left = 224
    Top = 280
  end
  object prcU_DruckZeitpunktPDF_PerformanceInfo: TADOStoredProc
    Connection = Connection
    ProcedureName = 'U_DruckZeitpunktPDF_PerformanceInfo'
    Parameters = <>
    Left = 392
    Top = 240
  end
  object prcU_PerformanceInfo_Patch_ErstellZeitpunktPB: TADOStoredProc
    Connection = Connection
    ProcedureName = 'U_PerformanceInfo_Patch_ErstellZeitpunktPB'
    Parameters = <>
    Left = 448
    Top = 320
  end
end
