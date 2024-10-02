object TCPdata: TTCPdata
  OldCreateOrder = False
  OnCreate = DataModuleCreate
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
    OnStatus = ServerStatus
    Bindings = <>
    DefaultPort = 0
    OnExecute = ServerExecute
    Left = 96
    Top = 40
  end
end
