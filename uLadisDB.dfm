object LadisDB: TLadisDB
  OldCreateOrder = False
  Height = 478
  Width = 588
  object mtProbe: TClientDataSet
    Active = True
    Aggregates = <>
    FieldDefs = <
      item
        Name = 'ID'
        DataType = ftAutoInc
      end
      item
        Name = 'PIData'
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
      end>
    IndexDefs = <
      item
        Name = 'mtProbeIndex1'
        Fields = 'ID'
      end>
    Params = <>
    StoreDefs = True
    Left = 72
    Top = 40
    Data = {
      020500009619E0BD010000001800000032000000000003000000020502494404
      0001000000010007535542545950450200490008004175746F696E6300065049
      4461746104000100000000000550494C666402000200000000000D4B756E6465
      6E6E756D6D65723004000100000000000D4B756E64656E6E756D6D6572310200
      0200000000000D4B756E64656E6E756D6D6572320400010000000000074B6F70
      69654E7204000100000000000B537472756B7475724B65790100490000000100
      055749445448020002000B000D416267657363686C6F7373656E010002000000
      00000E476573616D7465726765626E697301000200000000000C566F726C6165
      756669674B7A010002000000000005505644617404000100000000000550564C
      666402000200000000000C5744447275636B5374756665010002000000000009
      5042537072616368650100020000000000084572666173734B7A020002000000
      00000D50726F62656E45696E67616E6704000100000000000A56657266616C6C
      44617404000100000000000A45696E67616E6750657202000200000000000A56
      65727061636B756E67020002000000000006416E7A61686C0100490000000100
      055749445448020002001E000A54656D70657261747572010049000000010005
      574944544802000200050009536963686572756E6702000200000000000D5369
      6368747072756566756E670100490000000100055749445448020002001E0005
      496E666F7304004B000000010007535542545950450200490005005465787400
      0750726F64756B74010049000000010005574944544802000200280007436861
      726765310100490000000100055749445448020002004B000743686172676532
      0100490000000100055749445448020002004B000E50726F62656E656E746E61
      686D650100490000000100055749445448020002001E00095465726D696E4461
      7404000100000000000A5465726D696E5A656974040001000000000008496E74
      4669726D61010049000000010005574944544802000200140009496E744C616E
      644B7A01004900000001000557494454480200020003000B4C61676572726175
      6D4B7A02000200000000000F4865726B756E6674736C616E644B7A0100490000
      0001000557494454480200020003000E496E744B6F706965724772756E640400
      4B0000000100075355425459504502004900050054657874000B506142656D65
      726B756E6704004B000000010007535542545950450200490005005465787400
      0C53696567656C6E756D6D657201004900000001000557494454480200020014
      000D50726F624C616765725A656974020002000000000008486973746F726965
      04004B0000000100075355425459504502004900050054657874000744727563
      6B4B7A010002000000000007535042566572730100020000000000075350425F
      50417304004B0000000100075355425459504502004900050054657874000753
      50425F44617404000100000000000F5350425F426575727465696C756E670400
      4B000000010007535542545950450200490005005465787400064F6E486F6C64
      01000200000000000A4E6163686D757374657201000200000000000F56657273
      656E6465724C616E644B7A01004900000001000557494454480200020003000B
      5042537072616368654578010002000000000007436861726765330100490000
      000100055749445448020002004B0001000C4155544F494E4356414C55450400
      010001000000}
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
    Active = True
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
    Params = <>
    StoreDefs = True
    Left = 72
    Top = 152
    Data = {
      BC0000009619E0BD010000001800000008000000000003000000BC0002494404
      0001000000010007535542545950450200490008004175746F696E6300085265
      6650726F62650400010000000000034172740400010000000000055764576572
      0200020000000000055764477270010002000000000005576444617404000100
      00000000095465726D696E44617404000100000000000A5465726D696E5A6569
      74040001000000000001000C4155544F494E4356414C55450400010001000000}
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
    Active = True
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
    Params = <>
    StoreDefs = True
    Left = 72
    Top = 208
    Data = {
      C10100009619E0BD010000001800000016000000000003000000C10102494404
      0001000000010007535542545950450200490008004175746F696E6300085265
      6650726F626504000100000000000341727404000100000000000450614E7204
      0001000000000005504244617404000100000000000550424C66640200020000
      00000004554C666401000200000000000653746174757301000200000000000D
      507275656645726765626E697301000200000000000A4162676573656E646574
      01000200000000000F466962754175736765676562656E5F0100020000000000
      09467565724B756E646501000200000000000F4E616368756E74657273756368
      4E7201000200000000000D57656E6E44616E6E5461624E720100020000000000
      095465726D696E44617404000100000000000A5465726D696E5A656974040001
      00000000000754656D70536E72040001000000000006414253656E7401000200
      000000000B5374617475734C61626F7201000200000000000947656E65686D69
      677401000200000000000F5A757361747A5042344B756E644E72040001000000
      000003504F41040002000000000001000C4155544F494E4356414C5545040001
      0001000000}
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
  object mtPruef: TClientDataSet
    Active = True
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
      end>
    IndexDefs = <
      item
        Name = 'mtPruefIndex1'
        Fields = 'RefProbe'
      end>
    Params = <>
    StoreDefs = True
    Left = 72
    Top = 264
    Data = {
      440400009619E0BD01000000180000002F000000000003000000440402494404
      0001000000010007535542545950450200490008004175746F696E6300085265
      6650726F6265040001000000000005506944617404000100000000000550694C
      6664020002000000000004554C66640100020000000000055062446174040001
      00000000000550624C666402000200000000000850624B6F72724E7201000200
      000000000450614E7204000100000000000A416E616C79736561727404000100
      000000000E556E746572736368726966744E7202000200000000000653746174
      757301000200000000000E476573616D7445726765626E697301000200000000
      000C416B6B72656469746965727401000200000000000C556E74657261756674
      72616701000200000000000F556E746572617566747261675765720400010000
      00000009426567696E6E576572020002000000000009426567696E6E44617404
      000100000000000A426567696E6E5A656974040001000000000007456E646557
      6572020002000000000007456E6465446174040001000000000008456E64655A
      65697404000100000000000B426575727465696C756E6704004B000000010007
      5355425459504502004900050054657874000C41627363686C75737344617404
      00010000000000084572666173734B7A02000200000000000D4B756E64656E41
      7566747261670100490000000100055749445448020002001E00095665727344
      6174756D04000100000000001245726765626E6973546578744E724172723104
      000100000000001245726765626E6973546578744E7241727232040001000000
      00001245726765626E6973546578744E72417272330400010000000000124572
      6765626E6973546578744E724172723404000100000000001245726765626E69
      73546578744E7241727235040001000000000008486973746F72696504004B00
      000001000753554254595045020049000500546578740016504247656E65686D
      6967756E6747656E65686D696774010002000000000010504247656E65686D69
      67756E67576572020002000000000010504247656E65686D6967756E67446174
      040001000000000011504247656E65686D6967756E675A656974040001000000
      00000F5069496E4C61626F7253746174757301000200000000000E5069496E4C
      61626F72576572496E02000200000000000E5069496E4C61626F72446174496E
      04000100000000000F5069496E4C61626F725A656974496E0400010000000000
      0F5069496E4C61626F7257657241757302000200000000000F5069496E4C6162
      6F724461744175730400010000000000105069496E4C61626F725A6569744175
      730400010000000000155374616E646172645465787456657277656E64656E01
      0002000000000003504F41040002000000000015507275656661756674726167
      4B617465676F726965010002000000000001000C4155544F494E4356414C5545
      0400010001000000}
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
    end
    object mtPruefAnalyseart: TIntegerField
      FieldName = 'Analyseart'
    end
    object mtPruefUnterschriftNr: TWordField
      FieldName = 'UnterschriftNr'
    end
    object mtPruefStatus: TByteField
      FieldName = 'Status'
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
  end
  object mtNachuntersuch: TClientDataSet
    Active = True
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
    Params = <>
    StoreDefs = True
    Left = 72
    Top = 96
    Data = {
      B50000009619E0BD010000001800000007000000000003000000B50002494404
      0001000000010007535542545950450200490008004175746F696E6300085265
      6650726F62650400010000000000064E616368416D0400010000000000095465
      726D696E44617404000100000000000A5465726D696E5A656974040001000000
      0000074E6163685765720200020000000000074E616368506572010002000000
      000001000C4155544F494E4356414C55450400010001000000}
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
    Active = True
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
    Params = <>
    StoreDefs = True
    Left = 248
    Top = 40
    Data = {
      E10000009619E0BD010000001800000009000000000003000000E10002494404
      0001000000010007535542545950450200490008004175746F696E6300085265
      66507275656604000100000000000B45696E676574726167656E010002000000
      00000845726765626E697301000200000000000B4669784C6973744974656D02
      000200000000000B5661724C6973744974656D02000200000000000B5765724C
      6973744974656D02000200000000000457657274080004000000000009456E41
      6C744D657468010002000000000001000C4155544F494E4356414C5545040001
      0001000000}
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
    Active = True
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
    Params = <>
    StoreDefs = True
    Left = 248
    Top = 96
    Data = {
      120100009619E0BD01000000180000000B000000000003000000120102494404
      0001000000010007535542545950450200490008004175746F696E6300085265
      66507275656604000100000000000C4D696E57657274477275656E0800040000
      0000000C4D617857657274477275656E08000400000000000B4D696E57657274
      47656C6208000400000000000B4D61785765727447656C620800040000000000
      094D6178576572744E6E0800040000000000094D6178576572744E6208000400
      000000000745696E686569740100490000000100055749445448020002001400
      02647001000200000000000B45696E676574726167656E010002000000000001
      000C4155544F494E4356414C55450400010001000000}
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
end
