object LafaktuMemData: TLafaktuMemData
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  Height = 228
  Width = 204
  object memFaktuPos: TClientDataSet
    Aggregates = <>
    Params = <>
    Left = 56
    Top = 48
    object memFaktuPosClientID: TAutoIncField
      FieldName = 'ClientID'
    end
    object memFaktuPosDB_ID: TIntegerField
      FieldName = 'DB_ID'
    end
    object memFaktuPosLaNummer: TIntegerField
      FieldName = 'LaNummer'
    end
    object memFaktuPosBezeichnung: TStringField
      FieldName = 'Bezeichnung'
      Size = 60
    end
    object memFaktuPosMenge: TFloatField
      FieldName = 'Menge'
    end
    object memFaktuPosEinzelpreis: TFloatField
      FieldName = 'Einzelpreis'
    end
    object memFaktuPosGesamtNetto: TLargeintField
      FieldName = 'GesamtNetto'
    end
    object memFaktuPosRabattPreis: TLargeintField
      FieldName = 'RabattPreis'
    end
    object memFaktuPosCalcRabattPreis: TFloatField
      FieldKind = fkCalculated
      FieldName = 'CalcRabattPreis'
      Calculated = True
    end
    object memFaktuPosCalcGesamtNetto: TFloatField
      FieldKind = fkCalculated
      FieldName = 'CalcGesamtNetto'
      Calculated = True
    end
    object memFaktuPosMwstKz: TSmallintField
      FieldName = 'MwstKz'
    end
    object memFaktuPosGesamtBrutto: TLargeintField
      FieldName = 'GesamtBrutto'
    end
    object memFaktuPosCalcGesamtBrutto: TFloatField
      FieldKind = fkCalculated
      FieldName = 'CalcGesamtBrutto'
      Calculated = True
    end
    object memFaktuPosEinheit: TStringField
      FieldName = 'Einheit'
      Size = 10
    end
    object memFaktuPosBemerkungsKz: TIntegerField
      FieldName = 'BemerkungsKz'
    end
    object memFaktuPosPaketFlag: TSmallintField
      FieldName = 'PaketFlag'
    end
    object memFaktuPosStrukturKey: TStringField
      FieldName = 'StrukturKey'
      Size = 11
    end
    object memFaktuPosEinzelUSD: TFloatField
      FieldName = 'EinzelUSD'
    end
    object memFaktuPosGesamtUSD: TLargeintField
      FieldName = 'GesamtUSD'
    end
    object memFaktuPosCalcGesamtUSD: TFloatField
      FieldName = 'CalcGesamtUSD'
    end
    object memFaktuPosRabattPrz: TFloatField
      FieldName = 'RabattPrz'
    end
    object memFaktuPosBold: TSmallintField
      FieldName = 'Bold'
    end
    object memFaktuPosStatusTest: TSmallintField
      FieldName = 'StatusTest'
    end
  end
  object memFaktuKopf: TClientDataSet
    Aggregates = <>
    Params = <>
    Left = 56
    Top = 120
    object memFaktuKopfClientID: TAutoIncField
      FieldName = 'ClientID'
    end
    object memFaktuKopfDB_ID: TIntegerField
      FieldName = 'DB_ID'
    end
    object memFaktuKopfNummer: TIntegerField
      FieldName = 'Nummer'
    end
    object memFaktuKopfRechGut: TStringField
      FieldName = 'RechGut'
      Size = 10
    end
    object memFaktuKopfKuerzel: TStringField
      FieldName = 'Kuerzel'
      Size = 40
    end
    object memFaktuKopfAenderungsDatum: TDateTimeField
      FieldName = 'AenderungsDatum'
    end
    object memFaktuKopfKuNummer: TIntegerField
      FieldName = 'KuNummer'
    end
    object memFaktuKopfKuName1: TStringField
      FieldName = 'KuName1'
      Size = 40
    end
    object memFaktuKopfKuName2: TStringField
      FieldName = 'KuName2'
      Size = 40
    end
    object memFaktuKopfKuStrasse: TStringField
      FieldName = 'KuStrasse'
      Size = 40
    end
    object memFaktuKopfKuOrt: TStringField
      FieldName = 'KuOrt'
      Size = 40
    end
    object memFaktuKopfKuTelefon: TStringField
      FieldName = 'KuTelefon'
    end
    object memFaktuKopfLiNummer: TIntegerField
      FieldName = 'LiNummer'
    end
    object memFaktuKopfLiName1: TStringField
      FieldName = 'LiName1'
      Size = 40
    end
    object memFaktuKopfLiName2: TStringField
      FieldName = 'LiName2'
      Size = 40
    end
    object memFaktuKopfLiStrasse: TStringField
      FieldName = 'LiStrasse'
      Size = 40
    end
    object memFaktuKopfLiBemerkung: TBlobField
      FieldName = 'LiBemerkung'
      Size = 80
    end
    object memFaktuKopfKuLand: TStringField
      FieldName = 'KuLand'
    end
    object memFaktuKopfPreisTabelle: TIntegerField
      FieldName = 'PreisTabelle'
    end
    object memFaktuKopfBestellDatum: TDateTimeField
      FieldName = 'BestellDatum'
    end
    object memFaktuKopfCalcBestellDatum: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcBestellDatum'
      Calculated = True
    end
    object memFaktuKopfBestellName: TStringField
      FieldName = 'BestellName'
      Size = 40
    end
    object memFaktuKopfBestellZeichen: TStringField
      FieldName = 'BestellZeichen'
    end
    object memFaktuKopfUnserZeichen: TStringField
      FieldName = 'UnserZeichen'
    end
    object memFaktuKopfTermin: TDateTimeField
      FieldName = 'Termin'
    end
    object memFaktuKopfCalcTermin: TStringField
      FieldKind = fkCalculated
      FieldName = 'CalcTermin'
      Calculated = True
    end
    object memFaktuKopfFusstext: TBlobField
      FieldName = 'Fusstext'
      Size = 1500
    end
    object memFaktuKopfRechnungFlag: TIntegerField
      FieldName = 'RechnungFlag'
    end
    object memFaktuKopfRechDatum: TDateTimeField
      FieldName = 'RechDatum'
    end
    object memFaktuKopfCalcRechDat: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcRechDat'
      Calculated = True
    end
    object memFaktuKopfRechungNummer: TStringField
      FieldName = 'RechungNummer'
    end
    object memFaktuKopfRechnungNetto0: TFloatField
      FieldName = 'RechnungNetto0'
    end
    object memFaktuKopfRechnungNetto1: TFloatField
      FieldName = 'RechnungNetto1'
    end
    object memFaktuKopfRechnungNetto2: TFloatField
      FieldName = 'RechnungNetto2'
    end
    object memFaktuKopfRechnungNetto3: TFloatField
      FieldName = 'RechnungNetto3'
    end
    object memFaktuKopfCalcRechnungNetto0: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcRechnungNetto0'
      Calculated = True
    end
    object memFaktuKopfCalcRechnungNetto1: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcRechnungNetto1'
      Calculated = True
    end
    object memFaktuKopfCalcRechnungNetto2: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcRechnungNetto2'
      Calculated = True
    end
    object memFaktuKopfCalcRechnungNetto3: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcRechnungNetto3'
      Calculated = True
    end
    object memFaktuKopfRechnungMwst0: TFloatField
      FieldName = 'RechnungMwst0'
    end
    object memFaktuKopfCalcRechnungMwst0: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcRechnungMwst0'
      Calculated = True
    end
    object memFaktuKopfRechnungMwst1: TFloatField
      FieldName = 'RechnungMwst1'
    end
    object memFaktuKopfCalcRechnungMwst1: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcRechnungMwst1'
      Calculated = True
    end
    object memFaktuKopfRechnungMwst2: TFloatField
      FieldName = 'RechnungMwst2'
    end
    object memFaktuKopfCalcRechnungMwst2: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcRechnungMwst2'
      Calculated = True
    end
    object memFaktuKopfCalcRechnungBrutto: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcRechnungBrutto'
      Calculated = True
    end
    object memFaktuKopfRechnungBrutto0: TFloatField
      FieldName = 'RechnungBrutto0'
    end
    object memFaktuKopfRechnungBrutto1: TFloatField
      FieldName = 'RechnungBrutto1'
    end
    object memFaktuKopfRechnungBrutto2: TFloatField
      FieldName = 'RechnungBrutto2'
    end
    object memFaktuKopfCalcRechnungBrutto0: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcRechnungBrutto0'
      Calculated = True
    end
    object memFaktuKopfCalcRechnungBrutto1: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcRechnungBrutto1'
      Calculated = True
    end
    object memFaktuKopfCalcRechnungBrutto2: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcRechnungBrutto2'
      Calculated = True
    end
    object memFaktuKopfRechnungMwstSatz0: TFloatField
      FieldName = 'RechnungMwstSatz0'
    end
    object memFaktuKopfRechnungMwstSatz1: TFloatField
      FieldName = 'RechnungMwstSatz1'
    end
    object memFaktuKopfRechnungMwstSatz2: TFloatField
      FieldName = 'RechnungMwstSatz2'
    end
    object memFaktuKopfEndbetrag: TFloatField
      FieldName = 'Endbetrag'
    end
    object memFaktuKopfCalcEndbetrag: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcEndbetrag'
      Calculated = True
    end
    object memFaktuKopfSkontoTage: TSmallintField
      FieldName = 'SkontoTage'
    end
    object memFaktuKopfSkontoProzent: TFloatField
      FieldName = 'SkontoProzent'
    end
    object memFaktuKopfNettoTage: TSmallintField
      FieldName = 'NettoTage'
    end
    object memFaktuKopfSkontoAbzug: TFloatField
      FieldName = 'SkontoAbzug'
    end
    object memFaktuKopfCalcSkontoAbzug: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcSkontoAbzug'
      Calculated = True
    end
    object memFaktuKopfNettoZiel: TDateTimeField
      FieldName = 'NettoZiel'
    end
    object memFaktuKopfCalcNettoZiel: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcNettoZiel'
      Calculated = True
    end
    object memFaktuKopfSkontoZiel: TDateTimeField
      FieldName = 'SkontoZiel'
    end
    object memFaktuKopfCalcSkontoZiel: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcSkontoZiel'
      Calculated = True
    end
    object memFaktuKopfErledigt: TSmallintField
      FieldName = 'Erledigt'
    end
    object memFaktuKopfFibuFertig: TSmallintField
      FieldName = 'FibuFertig'
    end
    object memFaktuKopfKuName3: TStringField
      FieldName = 'KuName3'
      Size = 40
    end
    object memFaktuKopfSprache: TSmallintField
      FieldName = 'Sprache'
    end
    object memFaktuKopfMwstKz: TSmallintField
      FieldName = 'MwstKz'
    end
    object memFaktuKopfPaList0: TIntegerField
      FieldName = 'PaList0'
    end
    object memFaktuKopfPaList1: TIntegerField
      FieldName = 'PaList1'
    end
    object memFaktuKopfPaList2: TIntegerField
      FieldName = 'PaList2'
    end
    object memFaktuKopfPaList3: TIntegerField
      FieldName = 'PaList3'
    end
    object memFaktuKopfPaList4: TIntegerField
      FieldName = 'PaList4'
    end
    object memFaktuKopfPaList5: TIntegerField
      FieldName = 'PaList5'
    end
    object memFaktuKopfPaList6: TIntegerField
      FieldName = 'PaList6'
    end
    object memFaktuKopfPaList7: TIntegerField
      FieldName = 'PaList7'
    end
    object memFaktuKopfPaList8: TIntegerField
      FieldName = 'PaList8'
    end
    object memFaktuKopfPaList9: TIntegerField
      FieldName = 'PaList9'
    end
    object memFaktuKopfPaList10: TIntegerField
      FieldName = 'PaList10'
    end
    object memFaktuKopfPaList11: TIntegerField
      FieldName = 'PaList11'
    end
    object memFaktuKopfPaList12: TIntegerField
      FieldName = 'PaList12'
    end
    object memFaktuKopfPaList13: TIntegerField
      FieldName = 'PaList13'
    end
    object memFaktuKopfPaList14: TIntegerField
      FieldName = 'PaList14'
    end
    object memFaktuKopfPaList15: TIntegerField
      FieldName = 'PaList15'
    end
    object memFaktuKopfPaList16: TIntegerField
      FieldName = 'PaList16'
    end
    object memFaktuKopfPaList17: TIntegerField
      FieldName = 'PaList17'
    end
    object memFaktuKopfPaList18: TIntegerField
      FieldName = 'PaList18'
    end
    object memFaktuKopfPaList19: TIntegerField
      FieldName = 'PaList19'
    end
    object memFaktuKopfUmstId: TStringField
      FieldName = 'UmstId '
    end
    object memFaktuKopfAltRgKopf: TSmallintField
      FieldName = 'AltRgKopf'
    end
    object memFaktuKopfLeistVonDatum: TDateTimeField
      FieldName = 'LeistVonDatum'
    end
    object memFaktuKopfCalcLeistVonDatum: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcLeistVonDatum'
      Calculated = True
    end
    object memFaktuKopfLeistBisDat: TDateTimeField
      FieldName = 'LeistBisDat'
    end
    object memFaktuKopfCalcLeistBisDat: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcLeistBisDat'
      Calculated = True
    end
    object memFaktuKopfUsdEurKurs: TFloatField
      FieldName = 'UsdEurKurs'
    end
    object memFaktuKopfUsdEndbetrag: TFloatField
      FieldName = 'UsdEndbetrag'
    end
    object memFaktuKopfCalcUsdEndbetrag: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcUsdEndbetrag'
      Calculated = True
    end
    object memFaktuKopfSammelKz: TSmallintField
      FieldName = 'SammelKz'
    end
    object memFaktuKopfSammelRgNr: TIntegerField
      FieldName = 'SammelRgNr'
    end
  end
end
