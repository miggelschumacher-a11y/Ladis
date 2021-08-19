object LarborArbeitsListeData: TLarborArbeitsListeData
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  Height = 166
  Width = 381
  object cdListe: TClientDataSet
    Aggregates = <>
    Params = <>
    AfterOpen = cdListeAfterOpen
    Left = 48
    Top = 24
  end
  object LablistDB: TADOConnection
    ConnectionString = 
      'Provider=SQLOLEDB.1;Password=Winter2015!;Persist Security Info=T' +
      'rue;User ID=ladis;Initial Catalog=Ladis;Data Source=EDEUBREAPP00' +
      '3\SQLBRE03;Use Procedure for Prepare=1;Auto Translate=True;Packe' +
      't Size=4096;Workstation ID=ESEBREPC041;Use Encryption for Data=F' +
      'alse;Tag with column collation when possible=False'
    LoginPrompt = False
    Provider = 'SQLOLEDB.1'
    BeforeConnect = LablistDBBeforeConnect
    Left = 128
    Top = 24
  end
  object qrList: TADOQuery
    Connection = LablistDB
    CursorType = ctStatic
    AfterOpen = qrListAfterOpen
    Parameters = <
      item
        Name = 'PI'
        Attributes = [paSigned, paNullable]
        DataType = ftInteger
        Precision = 10
        Size = 4
        Value = Null
      end
      item
        Name = 'FK_ParamListe'
        Attributes = [paSigned]
        DataType = ftInteger
        Precision = 10
        Size = 4
        Value = Null
      end>
    SQL.Strings = (
      'SELECT ID'
      '      ,Datum'
      '      ,PI'
      '      ,FK_ParamListe'
      '  FROM Laborliste'
      '  where PI = :PI'
      '  and FK_ParamListe = :FK_ParamListe')
    Left = 208
    Top = 24
  end
  object qrLastPrintDate: TADOQuery
    Connection = LablistDB
    CursorType = ctStatic
    AfterOpen = qrLastPrintDateAfterOpen
    Parameters = <>
    SQL.Strings = (
      'select MAX(l.Datum) LastDate, p.Gruppe'
      'from Laborliste l'
      'join ParamListe p on p.id = l.fk_Paramliste'
      'where l.Datum >= '#39'2018-02-16'#39
      'group by p.Gruppe'
      'order by MAX(l.Datum) desc, p.Gruppe')
    Left = 288
    Top = 24
  end
  object qrParaListe: TADOQuery
    Connection = LablistDB
    CursorType = ctStatic
    AfterOpen = qrParaListeAfterOpen
    BeforeInsert = qrParaListeBeforeInsert
    BeforeRefresh = qrParaListeBeforeRefresh
    OnNewRecord = qrParaListeNewRecord
    Parameters = <>
    SQL.Strings = (
      'SELECT [ID]'
      '      ,[Gruppe]'
      '      ,[SatzNr]'
      '      ,[FixListeNr]'
      '  FROM [ParamListe]'
      'order by SatzNr,Gruppe,FixListeNr')
    Left = 48
    Top = 88
  end
end
