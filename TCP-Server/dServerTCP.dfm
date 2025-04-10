object ServerTCP: TServerTCP
  OldCreateOrder = False
  Height = 224
  Width = 154
  object Client: TIdTCPClient
    IOHandler = IO
    ConnectTimeout = 0
    IPVersion = Id_IPv4
    Port = 0
    ReadTimeout = -1
    Left = 48
    Top = 80
  end
  object Server: TIdTCPServer
    Bindings = <>
    DefaultPort = 0
    Left = 48
    Top = 32
  end
  object IO: TIdIOHandlerStack
    MaxLineAction = maException
    Port = 0
    DefaultPort = 0
    Left = 48
    Top = 128
  end
end
