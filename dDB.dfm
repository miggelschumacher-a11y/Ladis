object DataDB: TDataDB
  OldCreateOrder = False
  Height = 373
  Width = 438
  object MainCon: TADOConnection
    ConnectionString = 
      'Provider=SQLOLEDB.1;Password=Winter2015!;Persist Security Info=T' +
      'rue;User ID=ladis;Initial Catalog=Test_Ladis;Data Source=EDEUBRE' +
      'APP003\SQLBRE03;Use Procedure for Prepare=1;Auto Translate=True;' +
      'Packet Size=4096;Workstation ID=ESEBREPC041;Use Encryption for D' +
      'ata=False;Tag with column collation when possible=False'
    IsolationLevel = ilReadCommitted
    LoginPrompt = False
    Provider = 'SQLOLEDB.1'
    BeforeConnect = MainConBeforeConnect
    Left = 72
    Top = 32
  end
  object WirkstoffCon: TADOConnection
    ConnectionString = 
      'Provider=SQLOLEDB.1;Password=Winter2015!;Persist Security Info=T' +
      'rue;User ID=ladis;Initial Catalog=Test_Ladis;Data Source=EDEUBRE' +
      'APP003\SQLBRE03;Use Procedure for Prepare=1;Auto Translate=True;' +
      'Packet Size=4096;Workstation ID=ESEBREPC041;Use Encryption for D' +
      'ata=False;Tag with column collation when possible=False'
    IsolationLevel = ilReadCommitted
    LoginPrompt = False
    Provider = 'SQLOLEDB.1'
    BeforeConnect = MainConBeforeConnect
    Left = 176
    Top = 32
  end
  object MitarbeiterCon: TADOConnection
    ConnectionString = 
      'Provider=SQLOLEDB.1;Password=Winter2015!;Persist Security Info=T' +
      'rue;User ID=ladis;Initial Catalog=Test_Ladis;Data Source=EDEUBRE' +
      'APP003\SQLBRE03;Use Procedure for Prepare=1;Auto Translate=True;' +
      'Packet Size=4096;Workstation ID=ESEBREPC041;Use Encryption for D' +
      'ata=False;Tag with column collation when possible=False'
    IsolationLevel = ilReadCommitted
    LoginPrompt = False
    Provider = 'SQLOLEDB.1'
    BeforeConnect = MainConBeforeConnect
    Left = 72
    Top = 104
  end
  object VersandCon: TADOConnection
    ConnectionString = 
      'Provider=SQLOLEDB.1;Password=Winter2015!;Persist Security Info=T' +
      'rue;User ID=ladis;Initial Catalog=Test_Ladis;Data Source=EDEUBRE' +
      'APP003\SQLBRE03;Use Procedure for Prepare=1;Auto Translate=True;' +
      'Packet Size=4096;Workstation ID=ESEBREPC041;Use Encryption for D' +
      'ata=False;Tag with column collation when possible=False'
    IsolationLevel = ilReadCommitted
    LoginPrompt = False
    Provider = 'SQLOLEDB.1'
    BeforeConnect = MainConBeforeConnect
    Left = 176
    Top = 104
  end
  object AnalyseCon: TADOConnection
    ConnectionString = 
      'Provider=SQLOLEDB.1;Password=Winter2015!;Persist Security Info=T' +
      'rue;User ID=ladis;Initial Catalog=Test_Ladis;Data Source=EDEUBRE' +
      'APP003\SQLBRE03;Use Procedure for Prepare=1;Auto Translate=True;' +
      'Packet Size=4096;Workstation ID=ESEBREPC041;Use Encryption for D' +
      'ata=False;Tag with column collation when possible=False'
    IsolationLevel = ilReadCommitted
    LoginPrompt = False
    Provider = 'SQLOLEDB.1'
    BeforeConnect = MainConBeforeConnect
    Left = 72
    Top = 168
  end
  object EmailCon: TADOConnection
    ConnectionString = 
      'Provider=SQLOLEDB.1;Password=Winter2015!;Persist Security Info=T' +
      'rue;User ID=ladis;Initial Catalog=Test_Ladis;Data Source=EDEUBRE' +
      'APP003\SQLBRE03;Use Procedure for Prepare=1;Auto Translate=True;' +
      'Packet Size=4096;Workstation ID=ESEBREPC041;Use Encryption for D' +
      'ata=False;Tag with column collation when possible=False'
    IsolationLevel = ilReadCommitted
    LoginPrompt = False
    Provider = 'SQLOLEDB.1'
    BeforeConnect = MainConBeforeConnect
    Left = 176
    Top = 168
  end
end
