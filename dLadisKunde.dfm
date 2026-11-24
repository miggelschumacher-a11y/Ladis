object LadisKundeData: TLadisKundeData
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 480
  Width = 640
  object Conn: TADOConnection
    LoginPrompt = False
    BeforeConnect = ConnBeforeConnect
    Left = 48
    Top = 16
  end
  object qrKunde: TADOQuery
    Connection = Conn
    Parameters = <>
    Left = 48
    Top = 80
  end
  object qrAlleKunden: TADOQuery
    Connection = Conn
    Parameters = <>
    SQL.Strings = (
      'select * from Kunden')
    Left = 128
    Top = 80
  end
  object prcIU_LadisKunde: TADOStoredProc
    Connection = Conn
    ProcedureName = 'IU_LadisKunde'
    Parameters = <>
    Left = 48
    Top = 152
  end
  object prcD_LadisKunde: TADOStoredProc
    Connection = Conn
    ProcedureName = 'D_Kunde'
    Parameters = <>
    Left = 48
    Top = 216
  end
  object qrKundenOhneAktionVorStichtag: TADOQuery
    Connection = Conn
    Parameters = <
      item
        Name = 'Stichtag1'
        Size = -1
        Value = Null
      end
      item
        Name = 'Stichtag2'
        Size = -1
        Value = Null
      end>
    SQL.Strings = (
      'WITH LetzteProbe AS ('
      '    SELECT v.Nummer, MAX(p.PIDat) AS LetztesPiDat'
      '    FROM dbo.proben AS p'
      
        '    CROSS APPLY (VALUES (p.KundenNummer0), (p.KundenNummer1), (p' +
        '.KundenNummer2)) AS v(Nummer)'
      '    WHERE v.Nummer IS NOT NULL'
      '      AND p.PIDat IS NOT NULL'
      '    GROUP BY v.Nummer'
      '), LetzteRechnung AS ('
      '    SELECT v.Nummer, MAX(f.RechDat) AS LetztesRechDat'
      '    FROM dbo.FakturKopf_V AS f'
      '    CROSS APPLY (VALUES (f.KuNummer)) AS v(Nummer)'
      '    WHERE v.Nummer IS NOT NULL'
      '      AND f.RechDat IS NOT NULL'
      '    GROUP BY v.Nummer'
      ')'
      'SELECT'
      '      k.Nummer'
      '    , k.Firma'
      'FROM dbo.kunden AS k'
      'LEFT JOIN LetzteProbe    AS p ON p.Nummer = k.Nummer'
      'LEFT JOIN LetzteRechnung AS r ON r.Nummer = k.Nummer'
      'WHERE k.Nummer > 10'
      '  AND (IsNull(k.Deaktiviert, 0) = 1)'
      '  AND (IsNull(k.Sperrflag, 0) <> 2)'
      
        '  AND (p.LetztesPiDat   IS NULL OR p.LetztesPiDat   < :Stichtag1' +
        ')'
      
        '  AND (r.LetztesRechDat IS NULL OR r.LetztesRechDat < :Stichtag2' +
        ')'
      'ORDER BY k.Nummer;'
      '')
    Left = 192
    Top = 16
  end
end
