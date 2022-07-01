object MethodeData: TMethodeData
  OldCreateOrder = False
  Height = 232
  Width = 332
  object MethodeQuery: TADOQuery
    Active = True
    Connection = DB
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      '-- Wird zur Laufzeit neu gesetzt'
      'SELECT REC_ID'
      '      ,Nummer'
      '      ,Bezeichnung'
      '      ,Methode'
      '      ,VerfahrenD'
      '      ,VerfahrenE'
      '      ,VerfahrenExD'
      '      ,VerfahrenExE'
      '      ,Aenderungsdat'
      '      ,AccNac'
      '      ,fixiert'
      '      ,Selektion'
      '  FROM methode'
      '')
    Left = 72
    Top = 88
  end
  object DB: TADOConnection
    Connected = True
    ConnectionString = 
      'Provider=SQLOLEDB.1;Password=Winter2015!;Persist Security Info=T' +
      'rue;User ID=ladis;Initial Catalog=Test_Ladis;Data Source=EDEUBRE' +
      'APP003\SQLBRE03;Use Procedure for Prepare=1;Auto Translate=True;' +
      'Packet Size=4096;Workstation ID=ESEBREPC041;Use Encryption for D' +
      'ata=False;Tag with column collation when possible=False'
    IsolationLevel = ilReadCommitted
    LoginPrompt = False
    Provider = 'SQLOLEDB.1'
    Left = 72
    Top = 32
  end
end
