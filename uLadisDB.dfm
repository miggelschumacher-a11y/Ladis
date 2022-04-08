object LadisDB: TLadisDB
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 478
  Width = 588
  object mtProbe: TClientDataSet
    Aggregates = <>
    FieldDefs = <
      item
        Name = 'ID'
        Attributes = [faReadonly]
        DataType = ftAutoInc
      end
      item
        Name = 'PIDat'
        DataType = ftInteger
      end
      item
        Name = 'PILfd'
        DataType = ftWord
      end
      item
        Name = 'Kundennummer0'
        DataType = ftInteger
      end
      item
        Name = 'Kundennummer1'
        DataType = ftWord
      end
      item
        Name = 'Kundennummer2'
        DataType = ftInteger
      end
      item
        Name = 'KopieNr'
        DataType = ftInteger
      end
      item
        Name = 'StrukturKey'
        DataType = ftString
        Size = 11
      end
      item
        Name = 'Abgeschlossen'
        DataType = ftByte
      end
      item
        Name = 'Gesamtergebnis'
        DataType = ftByte
      end
      item
        Name = 'VorlaeufigKz'
        DataType = ftByte
      end
      item
        Name = 'PVDat'
        DataType = ftInteger
      end
      item
        Name = 'PVLfd'
        DataType = ftWord
      end
      item
        Name = 'WDDruckStufe'
        DataType = ftByte
      end
      item
        Name = 'PBSprache'
        DataType = ftByte
      end
      item
        Name = 'ErfassKz'
        DataType = ftWord
      end
      item
        Name = 'ProbenEingang'
        DataType = ftInteger
      end
      item
        Name = 'VerfallDat'
        DataType = ftInteger
      end
      item
        Name = 'EingangPer'
        DataType = ftWord
      end
      item
        Name = 'Verpackung'
        DataType = ftWord
      end
      item
        Name = 'Anzahl'
        DataType = ftString
        Size = 30
      end
      item
        Name = 'Temperatur'
        DataType = ftString
        Size = 5
      end
      item
        Name = 'Sicherung'
        DataType = ftWord
      end
      item
        Name = 'Sichtpruefung'
        DataType = ftString
        Size = 30
      end
      item
        Name = 'Infos'
        DataType = ftMemo
      end
      item
        Name = 'Produkt'
        DataType = ftString
        Size = 40
      end
      item
        Name = 'Charge1'
        DataType = ftString
        Size = 75
      end
      item
        Name = 'Charge2'
        DataType = ftString
        Size = 75
      end
      item
        Name = 'Probenentnahme'
        DataType = ftString
        Size = 30
      end
      item
        Name = 'TerminDat'
        DataType = ftInteger
      end
      item
        Name = 'TerminZeit'
        DataType = ftInteger
      end
      item
        Name = 'IntFirma'
        DataType = ftString
        Size = 20
      end
      item
        Name = 'IntLandKz'
        DataType = ftString
        Size = 3
      end
      item
        Name = 'LagerraumKz'
        DataType = ftWord
      end
      item
        Name = 'HerkunftslandKz'
        DataType = ftString
        Size = 3
      end
      item
        Name = 'IntKopierGrund'
        DataType = ftMemo
      end
      item
        Name = 'PaBemerkung'
        DataType = ftMemo
      end
      item
        Name = 'Siegelnummer'
        DataType = ftString
        Size = 20
      end
      item
        Name = 'ProbLagerZeit'
        DataType = ftWord
      end
      item
        Name = 'Historie'
        DataType = ftMemo
      end
      item
        Name = 'DruckKz'
        DataType = ftByte
      end
      item
        Name = 'SPBVers'
        DataType = ftByte
      end
      item
        Name = 'SPB_PAs'
        DataType = ftMemo
      end
      item
        Name = 'SPB_Dat'
        DataType = ftInteger
      end
      item
        Name = 'SPB_Beurteilung'
        DataType = ftMemo
      end
      item
        Name = 'OnHold'
        DataType = ftByte
      end
      item
        Name = 'Nachmuster'
        DataType = ftByte
      end
      item
        Name = 'VersenderLandKz'
        DataType = ftString
        Size = 3
      end
      item
        Name = 'PBSpracheEx'
        DataType = ftByte
      end
      item
        Name = 'Charge3'
        DataType = ftString
        Size = 75
      end
      item
        Name = 'K0Firma'
        DataType = ftString
        Size = 40
      end
      item
        Name = 'K1Firma'
        DataType = ftString
        Size = 40
      end
      item
        Name = 'K2Firma'
        DataType = ftString
        Size = 40
      end>
    IndexDefs = <
      item
        Name = 'mtProbeIndex1'
        Fields = 'ID'
      end>
    Params = <>
    StoreDefs = True
    OnCalcFields = mtProbeCalcFields
    Left = 72
    Top = 40
    object mtProbeID: TAutoIncField
      FieldName = 'ID'
    end
    object mtProbePIDat: TIntegerField
      FieldName = 'PIDat'
    end
    object mtProbePILfd: TWordField
      FieldName = 'PILfd'
    end
    object mtProbeKundennummer0: TIntegerField
      FieldName = 'Kundennummer0'
    end
    object mtProbeKundennummer1: TWordField
      FieldName = 'Kundennummer1'
    end
    object mtProbeKundennummer2: TIntegerField
      FieldName = 'Kundennummer2'
    end
    object mtProbeKopieNr: TIntegerField
      FieldName = 'KopieNr'
    end
    object mtProbeStrukturKey: TStringField
      FieldName = 'StrukturKey'
      Size = 11
    end
    object mtProbeAbgeschlossen: TByteField
      FieldName = 'Abgeschlossen'
    end
    object mtProbeGesamtergebnis: TByteField
      FieldName = 'Gesamtergebnis'
    end
    object mtProbeVorlaeufigKz: TByteField
      FieldName = 'VorlaeufigKz'
    end
    object mtProbePVDat: TIntegerField
      FieldName = 'PVDat'
    end
    object mtProbePVLfd: TWordField
      FieldName = 'PVLfd'
    end
    object mtProbeWDDruckStufe: TByteField
      FieldName = 'WDDruckStufe'
    end
    object mtProbePBSprache: TByteField
      FieldName = 'PBSprache'
    end
    object mtProbeErfassKz: TWordField
      FieldName = 'ErfassKz'
    end
    object mtProbeProbenEingang: TIntegerField
      FieldName = 'ProbenEingang'
    end
    object mtProbeVerfallDat: TIntegerField
      FieldName = 'VerfallDat'
    end
    object mtProbeEingangPer: TWordField
      FieldName = 'EingangPer'
    end
    object mtProbeVerpackung: TWordField
      FieldName = 'Verpackung'
    end
    object mtProbeAnzahl: TStringField
      FieldName = 'Anzahl'
      Size = 30
    end
    object mtProbeTemperatur: TStringField
      FieldName = 'Temperatur'
      Size = 5
    end
    object mtProbeSicherung: TWordField
      FieldName = 'Sicherung'
    end
    object Infos: TStringField
      FieldName = 'Sichtpruefung'
      Size = 30
    end
    object mtProbeInfos: TMemoField
      FieldName = 'Infos'
      BlobType = ftMemo
    end
    object mtProbeProdukt: TStringField
      FieldName = 'Produkt'
      Size = 40
    end
    object mtProbeCharge1: TStringField
      FieldName = 'Charge1'
      Size = 75
    end
    object mtProbeCharge2: TStringField
      FieldName = 'Charge2'
      Size = 75
    end
    object mtProbeProbenentnahme: TStringField
      FieldName = 'Probenentnahme'
      Size = 30
    end
    object mtProbeTerminDat: TIntegerField
      FieldName = 'TerminDat'
    end
    object mtProbeTerminZeit: TIntegerField
      FieldName = 'TerminZeit'
    end
    object mtProbeIntFirma: TStringField
      FieldName = 'IntFirma'
    end
    object mtProbeIntLandKz: TStringField
      FieldName = 'IntLandKz'
      Size = 3
    end
    object mtProbeLagerraumKz: TWordField
      FieldName = 'LagerraumKz'
    end
    object mtProbeHerkunftslandKz: TStringField
      FieldName = 'HerkunftslandKz'
      Size = 3
    end
    object mtProbeIntKopierGrund: TMemoField
      FieldName = 'IntKopierGrund'
      BlobType = ftMemo
    end
    object mtProbePaBemerkung: TMemoField
      FieldName = 'PaBemerkung'
      BlobType = ftMemo
    end
    object mtProbeSiegelnummer: TStringField
      FieldName = 'Siegelnummer'
    end
    object mtProbeProbLagerZeit: TWordField
      FieldName = 'ProbLagerZeit'
    end
    object mtProbeHistorie: TMemoField
      FieldName = 'Historie'
      BlobType = ftMemo
    end
    object mtProbeDruckKz: TByteField
      FieldName = 'DruckKz'
    end
    object mtProbeSPBVers: TByteField
      FieldName = 'SPBVers'
    end
    object mtProbeSPB_PAs: TMemoField
      FieldName = 'SPB_PAs'
      BlobType = ftMemo
    end
    object mtProbeSPB_Dat: TIntegerField
      FieldName = 'SPB_Dat'
    end
    object mtProbeSPB_Beurteilung: TMemoField
      FieldName = 'SPB_Beurteilung'
      BlobType = ftMemo
    end
    object mtProbeOnHold: TByteField
      FieldName = 'OnHold'
    end
    object mtProbeNachmuster: TByteField
      FieldName = 'Nachmuster'
    end
    object mtProbeVersenderLandKz: TStringField
      FieldName = 'VersenderLandKz'
      Size = 3
    end
    object mtProbePBSpracheEx: TByteField
      FieldName = 'PBSpracheEx'
    end
    object mtProbeCharge3: TStringField
      FieldName = 'Charge3'
      Size = 75
    end
    object mtProbeCalc_PI: TStringField
      FieldKind = fkCalculated
      FieldName = 'Calc_PI'
      Calculated = True
    end
    object mtProbeCalc_PI_Datum: TDateTimeField
      FieldKind = fkCalculated
      FieldName = 'Calc_PI_Datum'
      Calculated = True
    end
    object mtProbeK0Firma: TStringField
      FieldName = 'K0Firma'
      Size = 40
    end
    object mtProbeK1Firma: TStringField
      FieldName = 'K1Firma'
      Size = 40
    end
    object mtProbeK2Firma: TStringField
      FieldName = 'K2Firma'
      Size = 40
    end
  end
  object mtWennDann: TClientDataSet
    Aggregates = <>
    FieldDefs = <
      item
        Name = 'ID'
        DataType = ftAutoInc
      end
      item
        Name = 'RefProbe'
        DataType = ftInteger
      end
      item
        Name = 'Art'
        DataType = ftInteger
      end
      item
        Name = 'WdWer'
        DataType = ftWord
      end
      item
        Name = 'WdGrp'
        DataType = ftByte
      end
      item
        Name = 'WdDat'
        DataType = ftInteger
      end
      item
        Name = 'TerminDat'
        DataType = ftInteger
      end
      item
        Name = 'TerminZeit'
        DataType = ftInteger
      end>
    IndexDefs = <
      item
        Name = 'mtWennDannIndex2'
        Fields = 'RefProbe'
      end>
    IndexFieldNames = 'RefProbe'
    MasterFields = 'ID'
    MasterSource = srcProbe
    PacketRecords = 0
    Params = <>
    StoreDefs = True
    Left = 72
    Top = 152
    object mtWennDannID: TAutoIncField
      FieldName = 'ID'
    end
    object mtWennDannRefProbe: TIntegerField
      FieldName = 'RefProbe'
    end
    object mtWennDannArt: TIntegerField
      FieldName = 'Art'
    end
    object mtWennDannWdWer: TWordField
      FieldName = 'WdWer'
    end
    object mtWennDannWdGrp: TByteField
      FieldName = 'WdGrp'
    end
    object mtWennDannWdDat: TIntegerField
      FieldName = 'WdDat'
    end
    object mtWennDannTerminDat: TIntegerField
      FieldName = 'TerminDat'
    end
    object mtWennDannTerminZeit: TIntegerField
      FieldName = 'TerminZeit'
    end
  end
  object mtPruefAuftrag: TClientDataSet
    Aggregates = <>
    FieldDefs = <
      item
        Name = 'ID'
        DataType = ftAutoInc
      end
      item
        Name = 'RefProbe'
        DataType = ftInteger
      end
      item
        Name = 'Art'
        DataType = ftInteger
      end
      item
        Name = 'PaNr'
        DataType = ftInteger
      end
      item
        Name = 'PBDat'
        DataType = ftInteger
      end
      item
        Name = 'PBLfd'
        DataType = ftWord
      end
      item
        Name = 'ULfd'
        DataType = ftByte
      end
      item
        Name = 'Status'
        DataType = ftByte
      end
      item
        Name = 'PruefErgebnis'
        DataType = ftByte
      end
      item
        Name = 'Abgesendet'
        DataType = ftByte
      end
      item
        Name = 'FibuAusgegeben_'
        DataType = ftByte
      end
      item
        Name = 'FuerKunde'
        DataType = ftByte
      end
      item
        Name = 'NachuntersuchNr'
        DataType = ftByte
      end
      item
        Name = 'WennDannTabNr'
        DataType = ftByte
      end
      item
        Name = 'TerminDat'
        DataType = ftInteger
      end
      item
        Name = 'TerminZeit'
        DataType = ftInteger
      end
      item
        Name = 'TempSnr'
        DataType = ftInteger
      end
      item
        Name = 'ABSent'
        DataType = ftByte
      end
      item
        Name = 'StatusLabor'
        DataType = ftByte
      end
      item
        Name = 'Genehmigt'
        DataType = ftByte
      end
      item
        Name = 'ZusatzPB4KundNr'
        DataType = ftInteger
      end
      item
        Name = 'POA'
        DataType = ftLongWord
      end>
    IndexDefs = <
      item
        Name = 'mtPruefAuftragIndex1'
        Fields = 'RefProbe'
      end>
    IndexFieldNames = 'RefProbe'
    MasterFields = 'ID'
    MasterSource = srcProbe
    PacketRecords = 0
    Params = <>
    StoreDefs = True
    Left = 72
    Top = 208
    object mtPruefAuftragID: TAutoIncField
      FieldName = 'ID'
    end
    object mtPruefAuftragRefProbe: TIntegerField
      FieldName = 'RefProbe'
    end
    object mtPruefAuftragArt: TIntegerField
      FieldName = 'Art'
    end
    object mtPruefAuftragPaNr: TIntegerField
      FieldName = 'PaNr'
    end
    object mtPruefAuftragPBDat: TIntegerField
      FieldName = 'PBDat'
    end
    object mtPruefAuftragPBLfd: TWordField
      FieldName = 'PBLfd'
    end
    object mtPruefAuftragULfd: TByteField
      FieldName = 'ULfd'
    end
    object mtPruefAuftragStatus: TByteField
      FieldName = 'Status'
    end
    object mtPruefAuftragPruefErgebnis: TByteField
      FieldName = 'PruefErgebnis'
    end
    object mtPruefAuftragAbgesendet: TByteField
      FieldName = 'Abgesendet'
    end
    object mtPruefAuftragFibuAusgegeben_: TByteField
      FieldName = 'FibuAusgegeben_'
    end
    object mtPruefAuftragFuerKunde: TByteField
      FieldName = 'FuerKunde'
    end
    object mtPruefAuftragNachuntersuchNr: TByteField
      FieldName = 'NachuntersuchNr'
    end
    object mtPruefAuftragWennDannTabNr: TByteField
      FieldName = 'WennDannTabNr'
    end
    object mtPruefAuftragTerminDat: TIntegerField
      FieldName = 'TerminDat'
    end
    object mtPruefAuftragTerminZeit: TIntegerField
      FieldName = 'TerminZeit'
    end
    object mtPruefAuftragTempSnr: TIntegerField
      FieldName = 'TempSnr'
    end
    object mtPruefAuftragABSent: TByteField
      FieldName = 'ABSent'
    end
    object mtPruefAuftragStatusLabor: TByteField
      FieldName = 'StatusLabor'
    end
    object mtPruefAuftragGenehmigt: TByteField
      FieldName = 'Genehmigt'
    end
    object mtPruefAuftragZusatzPB4KundNr: TIntegerField
      FieldName = 'ZusatzPB4KundNr'
    end
    object mtPruefAuftragPOA: TLongWordField
      FieldName = 'POA'
    end
  end
  object ClientDataSet3: TClientDataSet
    Aggregates = <>
    Params = <>
    Left = 464
    Top = 192
  end
  object mtPruef: TClientDataSet
    Aggregates = <>
    AutoCalcFields = False
    FieldDefs = <
      item
        Name = 'ID'
        Attributes = [faReadonly]
        DataType = ftAutoInc
      end
      item
        Name = 'RefProbe'
        DataType = ftInteger
      end
      item
        Name = 'PiDat'
        DataType = ftInteger
      end
      item
        Name = 'PiLfd'
        DataType = ftWord
      end
      item
        Name = 'ULfd'
        DataType = ftByte
      end
      item
        Name = 'PbDat'
        DataType = ftInteger
      end
      item
        Name = 'PbLfd'
        DataType = ftWord
      end
      item
        Name = 'PbKorrNr'
        DataType = ftByte
      end
      item
        Name = 'PaNr'
        DataType = ftInteger
      end
      item
        Name = 'Analyseart'
        DataType = ftInteger
      end
      item
        Name = 'UnterschriftNr'
        DataType = ftWord
      end
      item
        Name = 'Status'
        DataType = ftByte
      end
      item
        Name = 'GesamtErgebnis'
        DataType = ftByte
      end
      item
        Name = 'Akkreditiert'
        DataType = ftByte
      end
      item
        Name = 'Unterauftrag'
        DataType = ftByte
      end
      item
        Name = 'UnterauftragWer'
        DataType = ftInteger
      end
      item
        Name = 'BeginnWer'
        DataType = ftWord
      end
      item
        Name = 'BeginnDat'
        DataType = ftInteger
      end
      item
        Name = 'BeginnZeit'
        DataType = ftInteger
      end
      item
        Name = 'EndeWer'
        DataType = ftWord
      end
      item
        Name = 'EndeDat'
        DataType = ftInteger
      end
      item
        Name = 'EndeZeit'
        DataType = ftInteger
      end
      item
        Name = 'Beurteilung'
        DataType = ftMemo
      end
      item
        Name = 'AbschlussDat'
        DataType = ftInteger
      end
      item
        Name = 'ErfassKz'
        DataType = ftWord
      end
      item
        Name = 'KundenAuftrag'
        DataType = ftString
        Size = 30
      end
      item
        Name = 'VersDatum'
        DataType = ftInteger
      end
      item
        Name = 'ErgebnisTextNrArr1'
        DataType = ftInteger
      end
      item
        Name = 'ErgebnisTextNrArr2'
        DataType = ftInteger
      end
      item
        Name = 'ErgebnisTextNrArr3'
        DataType = ftInteger
      end
      item
        Name = 'ErgebnisTextNrArr4'
        DataType = ftInteger
      end
      item
        Name = 'ErgebnisTextNrArr5'
        DataType = ftInteger
      end
      item
        Name = 'Historie'
        DataType = ftMemo
      end
      item
        Name = 'PBGenehmigungGenehmigt'
        DataType = ftByte
      end
      item
        Name = 'PBGenehmigungWer'
        DataType = ftWord
      end
      item
        Name = 'PBGenehmigungDat'
        DataType = ftInteger
      end
      item
        Name = 'PBGenehmigungZeit'
        DataType = ftInteger
      end
      item
        Name = 'PiInLaborStatus'
        DataType = ftByte
      end
      item
        Name = 'PiInLaborWerIn'
        DataType = ftWord
      end
      item
        Name = 'PiInLaborDatIn'
        DataType = ftInteger
      end
      item
        Name = 'PiInLaborZeitIn'
        DataType = ftInteger
      end
      item
        Name = 'PiInLaborWerAus'
        DataType = ftWord
      end
      item
        Name = 'PiInLaborDatAus'
        DataType = ftInteger
      end
      item
        Name = 'PiInLaborZeitAus'
        DataType = ftInteger
      end
      item
        Name = 'StandardTextVerwenden'
        DataType = ftByte
      end
      item
        Name = 'POA'
        DataType = ftLongWord
      end
      item
        Name = 'PruefauftragKategorie'
        DataType = ftByte
      end
      item
        Name = 'PI'
        DataType = ftLargeint
      end
      item
        Name = 'KundeNummer'
        DataType = ftInteger
      end
      item
        Name = 'KundeName1'
        DataType = ftString
        Size = 50
      end
      item
        Name = 'PbNr'
        DataType = ftLargeint
      end
      item
        Name = 'AnalyseName'
        DataType = ftString
        Size = 30
      end
      item
        Name = 'PB_Datum'
        DataType = ftDateTime
      end
      item
        Name = 'Ok'
        DataType = ftSmallint
      end>
    IndexDefs = <
      item
        Name = 'mtPruefIndex1'
        Fields = 'RefProbe'
      end
      item
        Name = 'mtPruefIndex11'
        Fields = 'PI'
      end
      item
        Name = 'mtPruefIndex12'
        Fields = 'PbNr'
      end
      item
        Name = 'mtPruefIndex13'
        Fields = 'AnalyseArt'
      end
      item
        Name = 'mtPruefIndex14'
        Fields = 'AnalyseName'
      end
      item
        Name = 'mtPruefIndex15'
        Fields = 'PB_Datum'
      end
      item
        Name = 'mtPruefIndex16'
        Fields = 'PaNr'
      end
      item
        Name = 'mtPruefIndex17'
        Fields = 'KundeNummer'
      end
      item
        Name = 'mtPruefIndex18'
        Fields = 'KundeName1'
      end>
    IndexFieldNames = 'RefProbe'
    MasterFields = 'ID'
    MasterSource = srcProbe
    PacketRecords = 0
    Params = <>
    StoreDefs = True
    OnNewRecord = mtPruefNewRecord
    Left = 72
    Top = 264
    object mtPruefID: TAutoIncField
      FieldName = 'ID'
    end
    object mtPruefRefProbe: TIntegerField
      FieldName = 'RefProbe'
    end
    object mtPruefPiDat: TIntegerField
      FieldName = 'PiDat'
    end
    object mtPruefPiLfd: TWordField
      FieldName = 'PiLfd'
    end
    object mtPruefULfd: TByteField
      FieldName = 'ULfd'
    end
    object mtPruefPbDat: TIntegerField
      FieldName = 'PbDat'
    end
    object mtPruefPbLfd: TWordField
      FieldName = 'PbLfd'
    end
    object mtPruefPbKorrNr: TByteField
      FieldName = 'PbKorrNr'
    end
    object mtPruefPaNr: TIntegerField
      FieldName = 'PaNr'
      OnGetText = mtPruefPaNrGetText
    end
    object mtPruefAnalyseart: TIntegerField
      FieldName = 'Analyseart'
      OnGetText = mtPruefPaNrGetText
    end
    object mtPruefUnterschriftNr: TWordField
      FieldName = 'UnterschriftNr'
    end
    object mtPruefStatus: TByteField
      FieldName = 'Status'
      OnGetText = mtPruefStatusGetText
    end
    object mtPruefGesamtErgebnis: TByteField
      FieldName = 'GesamtErgebnis'
    end
    object mtPruefAkkreditiert: TByteField
      FieldName = 'Akkreditiert'
    end
    object mtPruefUnterauftrag: TByteField
      FieldName = 'Unterauftrag'
    end
    object mtPruefUnterauftragWer: TIntegerField
      FieldName = 'UnterauftragWer'
    end
    object mtPruefBeginnWer: TWordField
      FieldName = 'BeginnWer'
    end
    object mtPruefBeginnDat: TIntegerField
      FieldName = 'BeginnDat'
    end
    object mtPruefBeginnZeit: TIntegerField
      FieldName = 'BeginnZeit'
    end
    object mtPruefEndeWer: TWordField
      FieldName = 'EndeWer'
    end
    object mtPruefEndeDat: TIntegerField
      FieldName = 'EndeDat'
    end
    object mtPruefEndeZeit: TIntegerField
      FieldName = 'EndeZeit'
    end
    object mtPruefBeurteilung: TMemoField
      FieldName = 'Beurteilung'
      BlobType = ftMemo
    end
    object mtPruefAbschlussDat: TIntegerField
      FieldName = 'AbschlussDat'
    end
    object mtPruefErfassKz: TWordField
      FieldName = 'ErfassKz'
    end
    object mtPruefKundenAuftrag: TStringField
      FieldName = 'KundenAuftrag'
      Size = 30
    end
    object mtPruefVersDatum: TIntegerField
      FieldName = 'VersDatum'
    end
    object mtPruefErgebnisTextNrArr1: TIntegerField
      FieldName = 'ErgebnisTextNrArr1'
    end
    object mtPruefErgebnisTextNrArr2: TIntegerField
      FieldName = 'ErgebnisTextNrArr2'
    end
    object mtPruefErgebnisTextNrArr3: TIntegerField
      FieldName = 'ErgebnisTextNrArr3'
    end
    object mtPruefErgebnisTextNrArr4: TIntegerField
      FieldName = 'ErgebnisTextNrArr4'
    end
    object mtPruefErgebnisTextNrArr5: TIntegerField
      FieldName = 'ErgebnisTextNrArr5'
    end
    object mtPruefHistorie: TMemoField
      FieldName = 'Historie'
      BlobType = ftMemo
    end
    object mtPruefPBGenehmigungGenehmigt: TByteField
      FieldName = 'PBGenehmigungGenehmigt'
    end
    object mtPruefPBGenehmigungWer: TWordField
      FieldName = 'PBGenehmigungWer'
    end
    object mtPruefPBGenehmigungDat: TIntegerField
      FieldName = 'PBGenehmigungDat'
    end
    object mtPruefPBGenehmigungZeit: TIntegerField
      FieldName = 'PBGenehmigungZeit'
    end
    object mtPruefPiInLaborStatus: TByteField
      FieldName = 'PiInLaborStatus'
    end
    object mtPruefPiInLaborWerIn: TWordField
      FieldName = 'PiInLaborWerIn'
    end
    object mtPruefPiInLaborDatIn: TIntegerField
      FieldName = 'PiInLaborDatIn'
    end
    object mtPruefPiInLaborZeitIn: TIntegerField
      FieldName = 'PiInLaborZeitIn'
    end
    object mtPruefPiInLaborWerAus: TWordField
      FieldName = 'PiInLaborWerAus'
    end
    object mtPruefPiInLaborDatAus: TIntegerField
      FieldName = 'PiInLaborDatAus'
    end
    object mtPruefPiInLaborZeitAus: TIntegerField
      FieldName = 'PiInLaborZeitAus'
    end
    object mtPruefStandardTextVerwenden: TByteField
      FieldName = 'StandardTextVerwenden'
    end
    object mtPruefPOA: TLongWordField
      FieldName = 'POA'
    end
    object mtPruefPruefauftragKategorie: TByteField
      FieldName = 'PruefauftragKategorie'
    end
    object mtPruefKundeNummer: TIntegerField
      FieldName = 'KundeNummer'
      OnGetText = mtPruefPaNrGetText
    end
    object mtPruefKundeName1: TStringField
      FieldName = 'KundeName1'
      Size = 50
    end
    object mtPruefAnalyseName: TStringField
      FieldName = 'AnalyseName'
      Size = 30
    end
    object mtPruefPB_Datum: TDateTimeField
      FieldName = 'PB_Datum'
      OnGetText = mtPruefPB_DatumGetText
    end
    object mtPruefPbNr: TLargeintField
      FieldName = 'PbNr'
      OnGetText = mtPruefPbNrGetText
    end
    object mtPruefPI: TLargeintField
      FieldName = 'PI'
    end
    object mtPruefOk: TSmallintField
      FieldName = 'Ok'
      OnGetText = mtPruefOkGetText
    end
  end
  object mtNachuntersuch: TClientDataSet
    Aggregates = <>
    FieldDefs = <
      item
        Name = 'ID'
        DataType = ftAutoInc
      end
      item
        Name = 'RefProbe'
        DataType = ftInteger
      end
      item
        Name = 'NachAm'
        DataType = ftInteger
      end
      item
        Name = 'TerminDat'
        DataType = ftInteger
      end
      item
        Name = 'TerminZeit'
        DataType = ftInteger
      end
      item
        Name = 'NachWer'
        DataType = ftWord
      end
      item
        Name = 'NachPer'
        DataType = ftByte
      end>
    IndexDefs = <
      item
        Name = 'mtNachuntersuchIndex1'
        Fields = 'RefProbe'
      end>
    IndexFieldNames = 'RefProbe'
    MasterFields = 'ID'
    MasterSource = srcProbe
    PacketRecords = 0
    Params = <>
    StoreDefs = True
    Left = 72
    Top = 96
    object mtNachuntersuchID: TAutoIncField
      FieldName = 'ID'
    end
    object mtNachuntersuchRefProbe: TIntegerField
      FieldName = 'RefProbe'
    end
    object mtNachuntersuchNachAm: TIntegerField
      FieldName = 'NachAm'
    end
    object mtNachuntersuchTerminDat: TIntegerField
      FieldName = 'TerminDat'
    end
    object mtNachuntersuchTerminZeit: TIntegerField
      FieldName = 'TerminZeit'
    end
    object mtNachuntersuchNachWer: TWordField
      FieldName = 'NachWer'
    end
    object mtNachuntersuchNachPer: TByteField
      FieldName = 'NachPer'
    end
  end
  object mtMesswert: TClientDataSet
    Aggregates = <>
    FieldDefs = <
      item
        Name = 'ID'
        DataType = ftAutoInc
      end
      item
        Name = 'RefPruef'
        DataType = ftInteger
      end
      item
        Name = 'Eingetragen'
        DataType = ftByte
      end
      item
        Name = 'Ergebnis'
        DataType = ftByte
      end
      item
        Name = 'FixListItem'
        DataType = ftWord
      end
      item
        Name = 'VarListItem'
        DataType = ftWord
      end
      item
        Name = 'WerListItem'
        DataType = ftWord
      end
      item
        Name = 'Wert'
        DataType = ftFloat
      end
      item
        Name = 'EnAltMeth'
        DataType = ftByte
      end>
    IndexDefs = <
      item
        Name = 'mtMesswertIndex1'
        Fields = 'RefPruef'
      end>
    IndexFieldNames = 'RefPruef'
    MasterFields = 'ID'
    MasterSource = srcPruef
    PacketRecords = 0
    Params = <>
    StoreDefs = True
    Left = 248
    Top = 40
    object mtMesswertID: TAutoIncField
      FieldName = 'ID'
    end
    object mtMesswertRefPruef: TIntegerField
      FieldName = 'RefPruef'
    end
    object mtMesswertEingetragen: TByteField
      FieldName = 'Eingetragen'
    end
    object mtMesswertErgebnis: TByteField
      FieldName = 'Ergebnis'
    end
    object mtMesswertFixListItem: TWordField
      FieldName = 'FixListItem'
    end
    object mtMesswertVarListItem: TWordField
      FieldName = 'VarListItem'
    end
    object mtMesswertWerListItem: TWordField
      FieldName = 'WerListItem'
    end
    object mtMesswertWert: TFloatField
      FieldName = 'Wert'
    end
    object mtMesswertEnAltMeth: TByteField
      FieldName = 'EnAltMeth'
    end
  end
  object mtBestGrenze: TClientDataSet
    Aggregates = <>
    FieldDefs = <
      item
        Name = 'ID'
        DataType = ftAutoInc
      end
      item
        Name = 'RefPruef'
        DataType = ftInteger
      end
      item
        Name = 'MinWertGruen'
        DataType = ftFloat
      end
      item
        Name = 'MaxWertGruen'
        DataType = ftFloat
      end
      item
        Name = 'MinWertGelb'
        DataType = ftFloat
      end
      item
        Name = 'MaxWertGelb'
        DataType = ftFloat
      end
      item
        Name = 'MaxWertNn'
        DataType = ftFloat
      end
      item
        Name = 'MaxWertNb'
        DataType = ftFloat
      end
      item
        Name = 'Einheit'
        DataType = ftString
        Size = 20
      end
      item
        Name = 'dp'
        DataType = ftByte
      end
      item
        Name = 'Eingetragen'
        DataType = ftByte
      end>
    IndexDefs = <
      item
        Name = 'mtBestGrenzeIndex1'
        Fields = 'RefPruef'
      end>
    IndexFieldNames = 'RefPruef'
    MasterFields = 'ID'
    MasterSource = srcPruef
    PacketRecords = 0
    Params = <>
    StoreDefs = True
    Left = 248
    Top = 96
    object mtBestGrenzeID: TAutoIncField
      FieldName = 'ID'
    end
    object mtBestGrenzeRefPruef: TIntegerField
      FieldName = 'RefPruef'
    end
    object mtBestGrenzeMinWertGruen: TFloatField
      FieldName = 'MinWertGruen'
    end
    object mtBestGrenzeMaxWertGruen: TFloatField
      FieldName = 'MaxWertGruen'
    end
    object mtBestGrenzeMinWertGelb: TFloatField
      FieldName = 'MinWertGelb'
    end
    object mtBestGrenzeMaxWertGelb: TFloatField
      FieldName = 'MaxWertGelb'
    end
    object mtBestGrenzeMaxWertNn: TFloatField
      FieldName = 'MaxWertNn'
    end
    object mtBestGrenzeMaxWertNb: TFloatField
      FieldName = 'MaxWertNb'
    end
    object mtBestGrenzeEinheit: TStringField
      FieldName = 'Einheit'
    end
    object mtBestGrenzedp: TByteField
      FieldName = 'dp'
    end
    object mtBestGrenzeEingetragen: TByteField
      FieldName = 'Eingetragen'
    end
  end
  object srcProbe: TJvDataSource
    DataSet = mtProbe
    Left = 152
    Top = 40
  end
  object srcPruef: TJvDataSource
    DataSet = mtPruef
    Left = 152
    Top = 264
  end
  object JvDataSource7: TJvDataSource
    Left = 464
    Top = 256
  end
end
