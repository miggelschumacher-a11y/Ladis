object MitarbeiterFormData: TMitarbeiterFormData
  OldCreateOrder = False
  Height = 197
  Width = 252
  object mdMitarbeiterOrdner: TClientDataSet
    Aggregates = <>
    Params = <>
    BeforeDelete = mdMitarbeiterOrdnerBeforeDelete
    OnPostError = mdMitarbeiterOrdnerPostError
    Left = 128
    Top = 40
  end
end
