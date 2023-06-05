object MethodeData: TMethodeData
  OldCreateOrder = False
  Height = 232
  Width = 332
  object MethodeQuery: TADOQuery
    Connection = DataDB.MainCon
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
    Left = 104
    Top = 88
  end
end
