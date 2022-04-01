object LadisDB: TLadisDB
  OldCreateOrder = False
  Height = 478
  Width = 588
  object mtProbe: TClientDataSet
    Aggregates = <>
    Params = <>
    Left = 72
    Top = 40
    object mtProbeID: TAutoIncField
      FieldName = 'ID'
    end
    object mtProbePIData: TIntegerField
      FieldName = 'PIData'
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
  end
  object mtWennDann: TClientDataSet
    Aggregates = <>
    Params = <>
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
    Params = <>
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
    Left = 448
    Top = 240
  end
  object ClientDataSet4: TClientDataSet
    Aggregates = <>
    Params = <>
    Left = 376
    Top = 232
  end
  object mtNachuntersuch: TClientDataSet
    Aggregates = <>
    Params = <>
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
end
