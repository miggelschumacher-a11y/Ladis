object DBdata: TDBdata
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  Height = 459
  Width = 586
  object Client: TIdTCPClient
    IOHandler = IdIOHandlerStack1
    ConnectTimeout = 0
    IPVersion = Id_IPv4
    Port = 0
    ReadTimeout = -1
    Left = 224
    Top = 224
  end
  object IdIOHandlerStack1: TIdIOHandlerStack
    MaxLineAction = maException
    Port = 0
    DefaultPort = 0
    Left = 344
    Top = 272
  end
  object Server: TIdTCPServer
    OnStatus = ServerStatus
    Bindings = <>
    DefaultPort = 0
    OnExecute = ServerExecute
    Left = 400
    Top = 176
  end
end
