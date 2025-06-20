object CheckData: TCheckData
  OldCreateOrder = False
  Height = 251
  Width = 374
  object qrPI_Probe_pruefauftrag: TADOQuery
    Connection = Conn
    Parameters = <
      item
        Name = 'VonPI'
        Size = -1
        Value = Null
      end>
    SQL.Strings = (
      
        'select distinct PINr from probe_pruefauftrag where PINr >= :VonP' +
        'I;')
    Left = 134
    Top = 124
  end
  object qrPI_SafePA_MasterDetail_V: TADOQuery
    Connection = Conn
    Parameters = <
      item
        Name = 'VonPI'
        Size = -1
        Value = Null
      end>
    SQL.Strings = (
      
        'select distinct PINr from SafePA_MasterDetail_V where PINr >= :V' +
        'onPI;')
    Left = 134
    Top = 74
  end
  object qrPI_PerformanceInfo_V: TADOQuery
    Connection = Conn
    Parameters = <
      item
        Name = 'VonPI'
        Size = -1
        Value = Null
      end>
    SQL.Strings = (
      'select distinct PI from performanceInfo_V where PI >= :VonPI;')
    Left = 134
    Top = 25
  end
  object qrPI_ProbenAnalyse_V: TADOQuery
    Connection = Conn
    Parameters = <
      item
        Name = 'VonPI'
        Size = -1
        Value = Null
      end>
    SQL.Strings = (
      'select distinct PI from probenAnalyse_V where PI >= :VonPI;')
    Left = 134
    Top = 173
  end
  object Conn: TADOConnection
    LoginPrompt = False
    BeforeConnect = ConnBeforeConnect
    Left = 24
    Top = 25
  end
end
