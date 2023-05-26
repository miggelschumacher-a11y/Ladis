object MethodeData: TMethodeData
  OldCreateOrder = False
  Height = 232
  Width = 332
  object MethodeQuery: TADOQuery
    Connection = DataDB.DB
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      '-- Wird zur Laufzeit neu gesetzt'
      'SELECT REC_ID'
      '      ,Nummer'
      '      ,Bezeichnung'
      '      ,Methode'
      '      ,VerfahrenD'
      '      ,VerfahrenE'
      '      ,VerfahrenExD'
      '      ,VerfahrenExE'
      '      ,Aenderungsdat'
      '      ,AccNac'
      '      ,fixiert'
      '      ,Selektion'
      '  FROM methode'
      '')
    Left = 72
    Top = 88
  end
end
