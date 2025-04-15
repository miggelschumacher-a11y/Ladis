object TCPdata: TTCPdata
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 336
  Width = 577
  object Client: TIdTCPClient
    IOHandler = IdIOHandlerStack1
    ConnectTimeout = 0
    IPVersion = Id_IPv4
    Port = 0
    ReadTimeout = -1
    Left = 96
    Top = 96
  end
  object IdIOHandlerStack1: TIdIOHandlerStack
    MaxLineAction = maException
    Port = 0
    DefaultPort = 0
    Left = 96
    Top = 160
  end
  object Server: TIdTCPServer
    Bindings = <>
    DefaultPort = 0
    Scheduler = IdSchedulerOfThreadPool1
    OnExecute = ServerExecute
    Left = 96
    Top = 40
  end
  object cdsClient: TClientDataSet
    Aggregates = <>
    IndexFieldNames = 'PC_NR'
    Params = <>
    Left = 224
    Top = 40
    object cdsClientID: TAutoIncField
      FieldName = 'ID'
    end
    object cdsClientIP: TStringField
      FieldName = 'IP'
      Size = 15
    end
    object cdsClientVorname: TStringField
      FieldName = 'Vorname'
      Size = 30
    end
    object cdsClientNachname: TStringField
      FieldName = 'Nachname'
      Size = 50
    end
    object cdsClientEingetragenAm: TDateTimeField
      FieldName = 'EingetragenAm'
    end
    object cdsClientPC_Nr: TSmallintField
      FieldName = 'PC_Nr'
    end
  end
  object IdSchedulerOfThreadPool1: TIdSchedulerOfThreadPool
    MaxThreads = 0
    Left = 216
    Top = 120
  end
end
