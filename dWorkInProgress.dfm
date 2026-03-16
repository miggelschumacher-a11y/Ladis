object WorkInProgressData: TWorkInProgressData
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 405
  Width = 711
  object Conn: TADOConnection
    LoginPrompt = False
    BeforeConnect = ConnBeforeConnect
    Left = 96
    Top = 48
  end
  object qrWIP: TADOQuery
    Connection = Conn
    Parameters = <>
    Left = 96
    Top = 104
  end
  object prcIU_WIP: TADOStoredProc
    Connection = Conn
    ProcedureName = 'IU_WorkInProgress'
    Parameters = <>
    Left = 96
    Top = 160
  end
  object prcD_WIP: TADOStoredProc
    Connection = Conn
    ProcedureName = 'D_WorkInProgress'
    Parameters = <>
    Left = 96
    Top = 216
  end
  object prcEmptyWIP: TADOStoredProc
    Connection = Conn
    ProcedureName = 'EmptyWorkInProgress'
    Parameters = <>
    Left = 96
    Top = 272
  end
  object qrArchivedWIP: TADOQuery
    Connection = Conn
    Parameters = <>
    Left = 176
    Top = 104
  end
  object prcIU_ArchivedWIP: TADOStoredProc
    Connection = Conn
    ProcedureName = 'IU_ArchivedWIP'
    Parameters = <>
    Left = 176
    Top = 160
  end
  object prcD_ArchivedWIP: TADOStoredProc
    Connection = Conn
    ProcedureName = 'D_ArchivedWIP'
    Parameters = <>
    Left = 176
    Top = 216
  end
  object qrIsArchivEmpty: TADOQuery
    Connection = Conn
    Parameters = <>
    SQL.Strings = (
      'select top 1 ID from WorkInProgress_V')
    Left = 272
    Top = 104
  end
  object prcU_ArchivedWIP_FakturDatum: TADOStoredProc
    Connection = Conn
    ProcedureName = 'U_ArchivedWIP_FakturDatum'
    Parameters = <>
    Left = 275
    Top = 166
  end
  object prcU_WIP_FakturDatum: TADOStoredProc
    Connection = Conn
    ProcedureName = 'U_WIP_FakturDatum'
    Parameters = <>
    Left = 275
    Top = 222
  end
  object cdsWIP_DB: TClientDataSet
    Aggregates = <>
    IndexFieldNames = 'PB'
    Params = <>
    Left = 456
    Top = 104
    object cdsWIP_DBPI: TStringField
      FieldName = 'PI'
      Size = 10
    end
    object cdsWIP_DBPB: TStringField
      FieldName = 'PB'
      Size = 11
    end
    object cdsWIP_DBFehlerText: TStringField
      FieldName = 'FehlerText'
      Size = 200
    end
    object cdsWIP_DBKategorie: TSmallintField
      FieldName = 'Kategorie'
    end
  end
end
