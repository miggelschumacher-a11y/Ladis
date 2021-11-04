object LafaktuMemData: TLafaktuMemData
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  Height = 228
  Width = 204
  object mtFakturPos: TClientDataSet
    Aggregates = <>
    Params = <>
    Left = 64
    Top = 120
    object mtFakturPosClientID: TAutoIncField
      FieldName = 'ClientID'
    end
    object mtFakturPosDB_ID: TIntegerField
      FieldName = 'DB_ID'
    end
    object mtFakturPosLaNummer: TIntegerField
      FieldName = 'LaNummer'
    end
    object mtFakturPosBezeichnung: TStringField
      FieldName = 'Bezeichnung'
      Size = 60
    end
    object mtFakturPosMenge: TFloatField
      FieldName = 'Menge'
    end
    object mtFakturPosEinzelpreis: TFloatField
      FieldName = 'Einzelpreis'
    end
    object mtFakturPosGesamtNetto: TLargeintField
      FieldName = 'GesamtNetto'
    end
    object mtFakturPosRabattPreis: TLargeintField
      FieldName = 'RabattPreis'
    end
    object mtFakturPosCalcRabattPreis: TFloatField
      FieldKind = fkCalculated
      FieldName = 'CalcRabattPreis'
      Calculated = True
    end
    object mtFakturPosCalcGesamtNetto: TFloatField
      FieldKind = fkCalculated
      FieldName = 'CalcGesamtNetto'
      Calculated = True
    end
    object mtFakturPosMwstKz: TSmallintField
      FieldName = 'MwstKz'
    end
    object mtFakturPosGesamtBrutto: TLargeintField
      FieldName = 'GesamtBrutto'
    end
    object mtFakturPosCalcGesamtBrutto: TFloatField
      FieldKind = fkCalculated
      FieldName = 'CalcGesamtBrutto'
      Calculated = True
    end
    object mtFakturPosEinheit: TStringField
      FieldName = 'Einheit'
      Size = 10
    end
    object mtFakturPosBemerkungsKz: TIntegerField
      FieldName = 'BemerkungsKz'
    end
    object mtFakturPosPaketFlag: TSmallintField
      FieldName = 'PaketFlag'
    end
    object mtFakturPosStrukturKey: TStringField
      FieldName = 'StrukturKey'
      Size = 11
    end
    object mtFakturPosEinzelUSD: TFloatField
      FieldName = 'EinzelUSD'
    end
    object mtFakturPosGesamtUSD: TLargeintField
      FieldName = 'GesamtUSD'
    end
    object mtFakturPosCalcGesamtUSD: TFloatField
      FieldName = 'CalcGesamtUSD'
    end
    object mtFakturPosRabattPrz: TFloatField
      FieldName = 'RabattPrz'
    end
    object mtFakturPosBold: TSmallintField
      FieldName = 'Bold'
    end
    object mtFakturPosStatusTest: TSmallintField
      FieldName = 'StatusTest'
    end
  end
  object mtFakturKopf: TClientDataSet
    Aggregates = <>
    Params = <>
    Left = 64
    Top = 40
    object mtFakturKopfClientID: TAutoIncField
      FieldName = 'ClientID'
    end
    object mtFakturKopfDB_ID: TIntegerField
      FieldName = 'DB_ID'
    end
    object mtFakturKopfNummer: TIntegerField
      FieldName = 'Nummer'
    end
    object mtFakturKopfRechGut: TStringField
      FieldName = 'RechGut'
      Size = 10
    end
    object mtFakturKopfKuerzel: TStringField
      FieldName = 'Kuerzel'
      Size = 40
    end
    object mtFakturKopfAenderungsDatum: TDateTimeField
      FieldName = 'AenderungsDatum'
    end
    object mtFakturKopfKuNummer: TIntegerField
      FieldName = 'KuNummer'
    end
    object mtFakturKopfKuName1: TStringField
      FieldName = 'KuName1'
      Size = 40
    end
    object mtFakturKopfKuName2: TStringField
      FieldName = 'KuName2'
      Size = 40
    end
    object mtFakturKopfKuStrasse: TStringField
      FieldName = 'KuStrasse'
      Size = 40
    end
    object mtFakturKopfKuOrt: TStringField
      FieldName = 'KuOrt'
      Size = 40
    end
    object mtFakturKopfKuTelefon: TStringField
      FieldName = 'KuTelefon'
    end
    object mtFakturKopfLiNummer: TIntegerField
      FieldName = 'LiNummer'
    end
    object mtFakturKopfLiName1: TStringField
      FieldName = 'LiName1'
      Size = 40
    end
    object mtFakturKopfLiName2: TStringField
      FieldName = 'LiName2'
      Size = 40
    end
    object mtFakturKopfLiStrasse: TStringField
      FieldName = 'LiStrasse'
      Size = 40
    end
    object mtFakturKopfLiBemerkung: TBlobField
      FieldName = 'LiBemerkung'
      Size = 80
    end
    object mtFakturKopfKuLand: TStringField
      FieldName = 'KuLand'
    end
    object mtFakturKopfPreisTabelle: TIntegerField
      FieldName = 'PreisTabelle'
    end
    object mtFakturKopfBestellDatum: TDateTimeField
      FieldName = 'BestellDatum'
    end
    object mtFakturKopfCalcBestellDatum: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcBestellDatum'
      Calculated = True
    end
    object mtFakturKopfBestellName: TStringField
      FieldName = 'BestellName'
      Size = 40
    end
    object mtFakturKopfBestellZeichen: TStringField
      FieldName = 'BestellZeichen'
    end
    object mtFakturKopfUnserZeichen: TStringField
      FieldName = 'UnserZeichen'
    end
    object mtFakturKopfTermin: TDateTimeField
      FieldName = 'Termin'
    end
    object mtFakturKopfCalcTermin: TStringField
      FieldKind = fkCalculated
      FieldName = 'CalcTermin'
      Calculated = True
    end
    object mtFakturKopfFusstext: TBlobField
      FieldName = 'Fusstext'
      Size = 1500
    end
    object mtFakturKopfRechnungFlag: TIntegerField
      FieldName = 'RechnungFlag'
    end
    object mtFakturKopfRechDatum: TDateTimeField
      FieldName = 'RechDatum'
    end
    object mtFakturKopfCalcRechDat: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcRechDat'
      Calculated = True
    end
    object mtFakturKopfRechungNummer: TStringField
      FieldName = 'RechungNummer'
    end
    object mtFakturKopfRechnungNetto0: TFloatField
      FieldName = 'RechnungNetto0'
    end
    object mtFakturKopfRechnungNetto1: TFloatField
      FieldName = 'RechnungNetto1'
    end
    object mtFakturKopfRechnungNetto2: TFloatField
      FieldName = 'RechnungNetto2'
    end
    object mtFakturKopfRechnungNetto3: TFloatField
      FieldName = 'RechnungNetto3'
    end
    object mtFakturKopfCalcRechnungNetto0: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcRechnungNetto0'
      Calculated = True
    end
    object mtFakturKopfCalcRechnungNetto1: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcRechnungNetto1'
      Calculated = True
    end
    object mtFakturKopfCalcRechnungNetto2: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcRechnungNetto2'
      Calculated = True
    end
    object mtFakturKopfCalcRechnungNetto3: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcRechnungNetto3'
      Calculated = True
    end
    object mtFakturKopfRechnungMwst0: TFloatField
      FieldName = 'RechnungMwst0'
    end
    object mtFakturKopfCalcRechnungMwst0: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcRechnungMwst0'
      Calculated = True
    end
    object mtFakturKopfRechnungMwst1: TFloatField
      FieldName = 'RechnungMwst1'
    end
    object mtFakturKopfCalcRechnungMwst1: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcRechnungMwst1'
      Calculated = True
    end
    object mtFakturKopfRechnungMwst2: TFloatField
      FieldName = 'RechnungMwst2'
    end
    object mtFakturKopfCalcRechnungMwst2: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcRechnungMwst2'
      Calculated = True
    end
    object mtFakturKopfCalcRechnungBrutto: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcRechnungBrutto'
      Calculated = True
    end
    object mtFakturKopfRechnungBrutto0: TFloatField
      FieldName = 'RechnungBrutto0'
    end
    object mtFakturKopfRechnungBrutto1: TFloatField
      FieldName = 'RechnungBrutto1'
    end
    object mtFakturKopfRechnungBrutto2: TFloatField
      FieldName = 'RechnungBrutto2'
    end
    object mtFakturKopfCalcRechnungBrutto0: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcRechnungBrutto0'
      Calculated = True
    end
    object mtFakturKopfCalcRechnungBrutto1: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcRechnungBrutto1'
      Calculated = True
    end
    object mtFakturKopfCalcRechnungBrutto2: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcRechnungBrutto2'
      Calculated = True
    end
    object mtFakturKopfRechnungMwstSatz0: TFloatField
      FieldName = 'RechnungMwstSatz0'
    end
    object mtFakturKopfRechnungMwstSatz1: TFloatField
      FieldName = 'RechnungMwstSatz1'
    end
    object mtFakturKopfRechnungMwstSatz2: TFloatField
      FieldName = 'RechnungMwstSatz2'
    end
    object mtFakturKopfEndbetrag: TFloatField
      FieldName = 'Endbetrag'
    end
    object mtFakturKopfCalcEndbetrag: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcEndbetrag'
      Calculated = True
    end
    object mtFakturKopfSkontoTage: TSmallintField
      FieldName = 'SkontoTage'
    end
    object mtFakturKopfSkontoProzent: TFloatField
      FieldName = 'SkontoProzent'
    end
    object mtFakturKopfNettoTage: TSmallintField
      FieldName = 'NettoTage'
    end
    object mtFakturKopfSkontoAbzug: TFloatField
      FieldName = 'SkontoAbzug'
    end
    object mtFakturKopfCalcSkontoAbzug: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcSkontoAbzug'
      Calculated = True
    end
    object mtFakturKopfNettoZiel: TDateTimeField
      FieldName = 'NettoZiel'
    end
    object mtFakturKopfCalcNettoZiel: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcNettoZiel'
      Calculated = True
    end
    object mtFakturKopfSkontoZiel: TDateTimeField
      FieldName = 'SkontoZiel'
    end
    object mtFakturKopfCalcSkontoZiel: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcSkontoZiel'
      Calculated = True
    end
    object mtFakturKopfErledigt: TSmallintField
      FieldName = 'Erledigt'
    end
    object mtFakturKopfFibuFertig: TSmallintField
      FieldName = 'FibuFertig'
    end
    object mtFakturKopfKuName3: TStringField
      FieldName = 'KuName3'
      Size = 40
    end
    object mtFakturKopfSprache: TSmallintField
      FieldName = 'Sprache'
    end
    object mtFakturKopfMwstKz: TSmallintField
      FieldName = 'MwstKz'
    end
    object mtFakturKopfPaList0: TIntegerField
      FieldName = 'PaList0'
    end
    object mtFakturKopfPaList1: TIntegerField
      FieldName = 'PaList1'
    end
    object mtFakturKopfPaList2: TIntegerField
      FieldName = 'PaList2'
    end
    object mtFakturKopfPaList3: TIntegerField
      FieldName = 'PaList3'
    end
    object mtFakturKopfPaList4: TIntegerField
      FieldName = 'PaList4'
    end
    object mtFakturKopfPaList5: TIntegerField
      FieldName = 'PaList5'
    end
    object mtFakturKopfPaList6: TIntegerField
      FieldName = 'PaList6'
    end
    object mtFakturKopfPaList7: TIntegerField
      FieldName = 'PaList7'
    end
    object mtFakturKopfPaList8: TIntegerField
      FieldName = 'PaList8'
    end
    object mtFakturKopfPaList9: TIntegerField
      FieldName = 'PaList9'
    end
    object mtFakturKopfPaList10: TIntegerField
      FieldName = 'PaList10'
    end
    object mtFakturKopfPaList11: TIntegerField
      FieldName = 'PaList11'
    end
    object mtFakturKopfPaList12: TIntegerField
      FieldName = 'PaList12'
    end
    object mtFakturKopfPaList13: TIntegerField
      FieldName = 'PaList13'
    end
    object mtFakturKopfPaList14: TIntegerField
      FieldName = 'PaList14'
    end
    object mtFakturKopfPaList15: TIntegerField
      FieldName = 'PaList15'
    end
    object mtFakturKopfPaList16: TIntegerField
      FieldName = 'PaList16'
    end
    object mtFakturKopfPaList17: TIntegerField
      FieldName = 'PaList17'
    end
    object mtFakturKopfPaList18: TIntegerField
      FieldName = 'PaList18'
    end
    object mtFakturKopfPaList19: TIntegerField
      FieldName = 'PaList19'
    end
    object mtFakturKopfAltRgKopf: TSmallintField
      FieldName = 'AltRgKopf'
    end
    object mtFakturKopfLeistVonDatum: TDateTimeField
      FieldName = 'LeistVonDatum'
    end
    object mtFakturKopfCalcLeistVonDatum: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcLeistVonDatum'
      Calculated = True
    end
    object mtFakturKopfLeistBisDat: TDateTimeField
      FieldName = 'LeistBisDat'
    end
    object mtFakturKopfCalcLeistBisDat: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcLeistBisDat'
      Calculated = True
    end
    object mtFakturKopfUsdEurKurs: TFloatField
      FieldName = 'UsdEurKurs'
    end
    object mtFakturKopfUsdEndbetrag: TFloatField
      FieldName = 'UsdEndbetrag'
    end
    object mtFakturKopfCalcUsdEndbetrag: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'CalcUsdEndbetrag'
      Calculated = True
    end
    object mtFakturKopfSammelKz: TSmallintField
      FieldName = 'SammelKz'
    end
    object mtFakturKopfSammelRgNr: TIntegerField
      FieldName = 'SammelRgNr'
    end
    object mtFakturKopfUmstId: TStringField
      FieldName = 'UmstId '
    end
  end
end
