object ClientTCP: TClientTCP
  OldCreateOrder = False
  Height = 292
  Width = 281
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
  object TcpServer1: TTcpServer
    OnAccept = TcpServer1Accept
    OnListening = TcpServer1Listening
    Left = 144
    Top = 32
  end
  object TcpClient1: TTcpClient
    OnReceive = TcpClient1Receive
    Left = 144
    Top = 88
  end
end
