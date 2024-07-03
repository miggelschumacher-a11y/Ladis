object FaktuTypeData: TFaktuTypeData
  OldCreateOrder = False
  Height = 455
  Width = 768
  object mtFaktuTyp: TClientDataSet
    Aggregates = <>
    FieldDefs = <>
    IndexDefs = <
      item
        Name = 'mtFaktuTypPA'
        Fields = 'PA'
      end
      item
        Name = 'mtFaktuTypKundePA'
        Fields = 'KundeNr;PA'
      end
      item
        Name = 'mtFaktuTypFaktuDatum'
      end
      item
        Name = 'mtFaktuTypKundeFaktuDatum'
      end
      item
        Name = 'mtFaktuTypRechnungNr'
        Fields = 'RechnungNr'
      end
      item
        Name = 'mtFaktuTypKundeRgNr'
        Fields = 'KundeNr;RechnungNr'
      end
      item
        Name = 'mtFaktuTypPiDatum'
        Fields = 'PiDatum'
      end
      item
        Name = 'mtFaktuTypKundeNrPiDatum'
        Fields = 'KundeNr;PiDatum'
      end>
    Params = <>
    StoreDefs = True
    Left = 112
    Top = 32
    object mtFaktuTypPA: TIntegerField
      FieldName = 'PA'
    end
    object mtFaktuTypKundeNr: TIntegerField
      FieldName = 'KundeNr'
    end
    object mtFaktuTypPiDatum: TDateTimeField
      FieldName = 'PiDatum'
    end
    object mtFaktuTypFaktuDatum: TDateTimeField
      FieldName = 'FaktuDatum'
    end
    object mtFaktuTypAnzahlPB: TIntegerField
      FieldName = 'AnzahlPB'
    end
    object mtFaktuTypEndPreis: TFloatField
      FieldName = 'EndPreis'
    end
    object mtFaktuTypRechnungNr: TIntegerField
      FieldName = 'RechnungNr'
    end
    object mtFaktuTypPaDatum: TDateTimeField
      FieldName = 'PaDatum'
    end
    object mtFaktuTypRechnungArt: TSmallintField
      FieldName = 'RechnungArt'
    end
    object mtFaktuTypErweiterbar: TSmallintField
      FieldName = 'Erweiterbar'
    end
  end
end
