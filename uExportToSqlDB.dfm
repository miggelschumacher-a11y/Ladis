object ExportToSqlDB_Data: TExportToSqlDB_Data
  OldCreateOrder = False
  Height = 284
  Width = 393
  object Conn: TADOConnection
    ConnectionString = 
      'Provider=SQLOLEDB.1;Password=Winter2015!;Persist Security Info=T' +
      'rue;User ID=ladis;Initial Catalog=Test_Ladis;Data Source=EDEUBRE' +
      'APP003\SQLBRE03;Use Procedure for Prepare=1;Auto Translate=True;' +
      'Packet Size=4096;Workstation ID=ESEBREPC041;Use Encryption for D' +
      'ata=False;Tag with column collation when possible=False'
    LoginPrompt = False
    Provider = 'SQLOLEDB.1'
    BeforeConnect = ConnBeforeConnect
    Left = 72
    Top = 48
  end
  object qrProbe: TADOQuery
    Connection = Conn
    CursorType = ctStatic
    Parameters = <
      item
        Name = 'PiNr'
        Attributes = [paNullable]
        DataType = ftWideString
        NumericScale = 255
        Precision = 255
        Size = 10
        Value = Null
      end>
    Prepared = True
    SQL.Strings = (
      'select'
      #9#9'PiNr'
      #9#9',PIDat'
      #9#9',PILfd'
      #9#9',KundenNummer0'
      #9#9',KundenNummer1'
      #9#9',KundenNummer2'
      #9#9',KopieNr'
      #9#9',StrukturKey'
      #9#9',Abgeschlossen'
      #9#9',Gesamtergebnis'
      #9#9',VorlaeufigKz'
      #9#9',PVDat'
      #9#9',PVLfd'
      #9#9',ErfassKz'
      #9#9',ProbenEingang'
      #9#9',VerfallDat'
      #9#9',EingangPer'
      #9#9',Verpackung'
      #9#9',Anzahl'
      #9#9',Temperatur'
      #9#9',Sicherung'
      #9#9',Sichtpruefung'
      #9#9',Infos'
      #9#9',Produkt'
      #9#9',Charge1'
      #9#9',Charge2'
      #9#9',Probenentnahme'
      #9#9',TerminDat'
      #9#9',TerminZeit'
      #9#9',IntFirma'
      #9#9',IntLandKz'
      #9#9',LagerraumKz'
      #9#9',HerkunftslandKz'
      #9#9',IntKopierGrund'
      #9#9',PaBemerkung'
      #9#9',Siegelnummer'
      #9#9',Probenlagerzeit'
      #9#9',Historie'
      #9#9',VersenderLand'
      'from dbo.proben'
      'where PINr = :PINr'
      '')
    Left = 72
    Top = 96
  end
  object qrPruef: TADOQuery
    Connection = Conn
    Parameters = <
      item
        Name = 'PiNr'
        Attributes = [paNullable]
        DataType = ftWideString
        NumericScale = 255
        Precision = 255
        Size = 10
        Value = Null
      end
      item
        Name = 'ULfd'
        Attributes = [paSigned, paNullable]
        DataType = ftBCD
        Precision = 6
        Size = 19
        Value = Null
      end>
    SQL.Strings = (
      'Select'
      #9#9'PiNr'
      #9#9',PiDat'
      #9#9',PiLfd'
      #9#9',ULfd'
      #9#9',PbDat'
      #9#9',PbLfd'
      #9#9',PbKorrNr'
      #9#9',PaNr'
      #9#9',Analyseart'
      #9#9',UnterschriftNr'
      #9#9',Status'
      #9#9',GesamtErgebnis'
      #9#9',Akkreditiert'
      #9#9',Unterauftrag'
      #9#9',UnterauftragWer'
      #9#9',Beginn_Wer'
      #9#9',Beginn_Dat'
      #9#9',Beginn_Zeit'
      #9#9',Ende_Wer'
      #9#9',Ende_Dat'
      #9#9',Ende_Zeit'
      #9#9',Beurteilung'
      #9#9',AbschlussDat'
      #9#9',ErfassKz'
      #9#9',KundenAuftrag'
      #9#9',VersDatum'
      #9#9',ErgebnisTextNrArr1'
      #9#9',ErgebnisTextNrArr2'
      #9#9',ErgebnisTextNrArr3'
      #9#9',ErgebnisTextNrArr4'
      #9#9',ErgebnisTextNrArr5'
      #9#9',Historie'
      #9#9',PBNr'
      #9#9',Monat'
      #9#9',Satz_Nr'
      #9#9',PBGenehm_Genehmigt'
      #9#9',PBGenehm_Wer'
      #9#9',PBGenehm_Dat'
      #9#9',PBGenehm_Zeit'
      #9#9',PiInLabor_Status'
      #9#9',PiInLabor_WerIn'
      #9#9',PiInLabor_DatIn'
      #9#9',PiInLabor_ZeitIn'
      #9#9',PiInLabor_WerAus'
      #9#9',PiInLabor_DatAus'
      #9#9',PiInLabor_ZeitAus'
      'from dbo.pruef'
      'where PiNr = :PiNr'
      'and ULfd = :ULfd'
      '')
    Left = 72
    Top = 160
  end
  object prProbePruefauftrag: TADOQuery
    Connection = Conn
    Parameters = <
      item
        Name = 'PINr'
        DataType = ftString
        Size = -1
        Value = Null
      end
      item
        Name = 'P_ULfd'
        DataType = ftInteger
        Size = -1
        Value = Null
      end>
    SQL.Strings = (
      'select'
      #9#9'PINr'
      #9#9',P_ULfd'
      #9#9',Art'
      #9#9',PaNr'
      #9#9',PBDat'
      #9#9',PBLfd'
      #9#9',ULfd'
      #9#9',Status'
      #9#9',PruefErgebnis'
      #9#9',Abgesendet'
      #9#9',FibuAusgegeben_'
      #9#9',FuerKunde'
      #9#9',NachuntersuchNr'
      #9#9',WennDannTabNr'
      #9#9',TerminDat'
      #9#9',TerminZeit'
      #9#9',TempSnr'
      #9#9',ABSent'
      #9#9',StatusLabor'
      #9#9',FuerKundeZ1'
      #9#9',FuerKundeZ2'
      #9#9',Genehmigt'
      #9#9',ZusatzPB4KundNr'
      'from  probe_pruefauftrag'
      'where PINr = :PINr'
      'and P_ULfd = :P_ULfd;'
      '')
    Left = 72
    Top = 216
  end
  object qrSuchProbe: TADOQuery
    Connection = Conn
    CursorType = ctStatic
    Parameters = <
      item
        Name = 'PiNr'
        Attributes = [paNullable]
        DataType = ftWideString
        NumericScale = 255
        Precision = 255
        Size = 10
        Value = Null
      end>
    Prepared = True
    SQL.Strings = (
      'select Rec_Id from proben where PiNr = :PiNr')
    Left = 160
    Top = 96
  end
end
