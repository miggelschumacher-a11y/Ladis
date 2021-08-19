object KundeEmailAdresseData: TKundeEmailAdresseData
  OldCreateOrder = False
  Height = 304
  Width = 374
  object DB: TADOConnection
    LoginPrompt = False
    BeforeConnect = DBBeforeConnect
    Left = 160
    Top = 32
  end
  object qrEmail: TADOQuery
    Connection = DB
    AfterOpen = qrEmailAfterOpen
    BeforePost = qrEmailBeforePost
    AfterPost = qrEmailAfterPost
    OnNewRecord = qrEmailNewRecord
    Parameters = <
      item
        Name = 'KundeNr'
        Size = -1
        Value = Null
      end>
    SQL.Strings = (
      'select * from Kunde_EmailAdresse where KundeNr = :KundeNr')
    Left = 104
    Top = 104
  end
end
