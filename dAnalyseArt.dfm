object AnalyseArtData: TAnalyseArtData
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  Height = 287
  Width = 285
  object dsAnalyseArtMaster: TClientDataSet
    Aggregates = <>
    Params = <>
    Left = 40
    Top = 24
  end
  object dsAnalyseArtDetail: TClientDataSet
    Aggregates = <>
    Params = <>
    Left = 40
    Top = 88
  end
  object srcAnalyseArtMaster: TDataSource
    DataSet = dsAnalyseArtMaster
    Left = 152
    Top = 24
  end
  object dsAnalyseTeil: TClientDataSet
    Aggregates = <>
    Params = <>
    Left = 40
    Top = 152
  end
end
