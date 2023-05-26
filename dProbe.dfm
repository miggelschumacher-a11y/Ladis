object ProbeData: TProbeData
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  Height = 297
  Width = 657
  object qrArbeit: TADOQuery
    Connection = DataDB.DB
    Parameters = <>
    Left = 104
    Top = 48
  end
  object prcD_ProbePruefauftragDuplikate: TADOStoredProc
    Connection = DataDB.DB
    ProcedureName = 'D_ProbePruefauftragDuplikate'
    Parameters = <>
    Left = 352
    Top = 96
  end
  object prcD_PruefDuplikate: TADOStoredProc
    Connection = DataDB.DB
    ProcedureName = 'D_PruefDuplikate'
    Parameters = <>
    Left = 352
    Top = 152
  end
  object prcD_ProbenDuplikate: TADOStoredProc
    Connection = DataDB.DB
    ProcedureName = 'D_ProbenDuplikate'
    Parameters = <>
    Left = 352
    Top = 40
  end
  object qrProbeDup: TADOQuery
    Connection = DataDB.DB
    Parameters = <
      item
        Name = 'AbPI'
        DataType = ftString
        Size = 10
        Value = Null
      end>
    Prepared = True
    SQL.Strings = (
      'select Rec_ID'
      '      ,PiNr'
      '   '#9'  ,PiDat'
      '  from Proben'
      'where PiNr = any ( select PiNr from Proben'
      '                    where PiNr > :AbPI'
      #9#9#9'  '#9'    group by PiNr having count(PiNr) > 1'
      #9#9#9'     )'
      'order by piNr')
    Left = 104
    Top = 112
  end
  object qrProbepruefAuftragDup: TADOQuery
    Connection = DataDB.DB
    Parameters = <
      item
        Name = 'AbPI'
        DataType = ftString
        Size = 10
        Value = Null
      end>
    Prepared = True
    SQL.Strings = (
      'select  ppa.rec_Id,'
      '        ppa.PiNr,'
      '        ppa.P_ulfd'
      #9#9'from Probe_Pruefauftrag ppa'
      'join ('
      #9#9'select PiNr,'
      #9#9'       P_Ulfd'
      #9'     from  Probe_Pruefauftrag'
      #9#9'where PiNr > :AbPI'
      #9#9'group by PiNr,P_Ulfd having count(PiNr) > 1'
      ') m on m.PiNr = ppa.PiNr'
      '   and m.P_ulfd = ppa.P_ulfd'
      '   order by ppa.PiNr, ppa.P_ulfd')
    Left = 104
    Top = 160
  end
  object qrPruefDup: TADOQuery
    Connection = DataDB.DB
    Parameters = <
      item
        Name = 'AbPI'
        DataType = ftString
        Size = 10
        Value = Null
      end>
    Prepared = True
    SQL.Strings = (
      'select pr.rec_Id,'
      '       pr.PiNr,'
      '       pr.ulfd'
      ' from  Pruef pr'
      'join ('
      '       select PiNr,'
      #9'          Ulfd'
      #9'    from  Pruef'
      '       where PiNr > :AbPI'
      '       group by PiNr,Ulfd having count(PiNr) > 1'
      '     )'
      #9' m on m.PiNr = pr.PiNr'
      '      and m.ulfd = pr.ulfd'
      'order by pr.PiNr,'
      '         pr.ulfd'
      '')
    Left = 104
    Top = 216
  end
end
