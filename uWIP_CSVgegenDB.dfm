object WIP_CSVgegenDB_Form: TWIP_CSVgegenDB_Form
  Left = 0
  Top = 0
  Caption = 'WIP_CSVgegenDB_Form'
  ClientHeight = 649
  ClientWidth = 1276
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poDesktopCenter
  OnClose = FormClose
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  TextHeight = 15
  object JvPanel1: TJvPanel
    AlignWithMargins = True
    Left = 10
    Top = 0
    Width = 1256
    Height = 649
    Margins.Left = 10
    Margins.Top = 0
    Margins.Right = 10
    Margins.Bottom = 0
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    ExplicitHeight = 639
    object JvSplitter1: TJvSplitter
      Left = 0
      Top = 369
      Width = 1256
      Height = 5
      Cursor = crVSplit
      Align = alTop
      ExplicitLeft = -3
      ExplicitTop = 403
      ExplicitWidth = 1276
    end
    object JvPanel4: TJvPanel
      Left = 0
      Top = 41
      Width = 1256
      Height = 328
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 0
      ExplicitTop = 40
      object lbDateiCSV: TLabel
        Left = 0
        Top = 0
        Width = 1256
        Height = 15
        Align = alTop
        Alignment = taCenter
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
        ExplicitWidth = 3
      end
      object grdWIP_DB: TJvDBGrid
        Left = 0
        Top = 15
        Width = 1256
        Height = 313
        Align = alClient
        BorderStyle = bsNone
        DataSource = srcWIP
        Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect]
        TabOrder = 0
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -12
        TitleFont.Name = 'Segoe UI'
        TitleFont.Style = []
        OnDrawColumnCell = grdWIP_DBDrawColumnCell
        SelectColumnsDialogStrings.Caption = 'Select columns'
        SelectColumnsDialogStrings.OK = '&OK'
        SelectColumnsDialogStrings.NoSelectionWarning = 'At least one column must be visible!'
        EditControls = <>
        RowsHeight = 19
        TitleRowHeight = 19
        Columns = <
          item
            Expanded = False
            FieldName = 'PI'
            Width = 82
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'Analysename'
            Width = 200
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'AnalyseNr'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'KundeName'
            Width = 200
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'KundeNr'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'PA_Nr'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'PA_Dat'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'PA_Status'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'PB_Nr'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'PB_Status'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'PaketNr'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'FaktuDat'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'VkPreis'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'Rabatt'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'Endpreis'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'Kost1'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'KostBetrag1'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'Kost2'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'KostBetrag2'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'Kost3'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'KostBetrag3'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'Kost4'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'KostBetrag4'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'Kost5'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'KostBetrag5'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'Konto'
            Visible = True
          end>
        Delphi2010OptionsMigrated = True
      end
    end
    object JvPanel5: TJvPanel
      Left = 0
      Top = 374
      Width = 1256
      Height = 275
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 1
      ExplicitHeight = 238
      object DBText1: TDBText
        Left = 0
        Top = 0
        Width = 1256
        Height = 17
        Align = alTop
        DataField = 'Datei'
        DataSource = srcWIP
        ExplicitLeft = 112
        ExplicitTop = 104
        ExplicitWidth = 65
      end
      object JvPanel3: TJvPanel
        Left = 0
        Top = 249
        Width = 1256
        Height = 26
        Align = alBottom
        BevelOuter = bvNone
        TabOrder = 0
        ExplicitTop = 239
        object lbGridDB: TLabel
          AlignWithMargins = True
          Left = 3
          Top = 7
          Width = 47
          Height = 16
          Margins.Top = 7
          Align = alLeft
          Caption = 'lbGridDB'
          ExplicitTop = 10
          ExplicitHeight = 20
        end
        object JvDBNavigator1: TJvDBNavigator
          Left = 53
          Top = 0
          Width = 1203
          Height = 26
          DataSource = srcWIP
          VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast]
          Align = alClient
          TabOrder = 0
          ExplicitLeft = 0
          ExplicitTop = 199
          ExplicitWidth = 1256
          ExplicitHeight = 25
        end
      end
      object DBMemo1: TDBMemo
        Left = 0
        Top = 17
        Width = 1256
        Height = 232
        Align = alClient
        BorderStyle = bsNone
        DataField = 'Text'
        DataSource = srcWIP
        TabOrder = 1
      end
    end
    object JvPanel2: TJvPanel
      Left = 0
      Top = 0
      Width = 1256
      Height = 41
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 2
      object Label1: TLabel
        Left = 0
        Top = 16
        Width = 53
        Height = 15
        Caption = 'CSV-Datei'
      end
      object edCSV: TJvEdit
        Left = 56
        Top = 11
        Width = 345
        Height = 23
        TabOrder = 0
        Text = ''
        OnExit = edCSVExit
      end
      object JvBitBtn1: TJvBitBtn
        Left = 403
        Top = 10
        Width = 25
        Height = 25
        Hint = 'Klicken'
        Glyph.Data = {
          F6060000424DF606000000000000360000002800000018000000180000000100
          180000000000C006000000000000000000000000000000000000FFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
          FFFFFFFFFF002185001D81001D81001D81001E81001E81001E81001E81001E81
          001F81001F81001F81001F81001F81001F81001F81001F81001F81001F81001F
          81002081002485FFFFFF0024893B6BB8439BE92F90E6308EE52E8CE52A8BE528
          88E52787E52586E52384E52183E51E7FE41D7EE41A7CE5187BE41778E41778E4
          1778E41778E41778E4187BE70D4FB60027890021887CB7EB5ABDFF40AFFF3FAE
          FF3DABFF3BA9FD37A7FD35A5FD33A2FD30A0FD2D9EFD2B9BFD2899FC2697FC24
          93FD2091FC1F8FFC1E8EFC1E8FFC1E8FFC1E92FF187AE700268800228D7CB4E8
          5ABEFF42B0FC42AEFC3FACFC3DAAFC3AA7FA37A5FA35A3FA33A0FA309EFA2D9C
          FA2B99FA2897F92695F92393FA2090F91E8EF91D8CF91D8CF91E8EFC177AE500
          278E00268F7DB6EC5CC0FF47B3FC45B2FC43AFFC41ADFC3DABFC3BA7FA39A5FA
          36A4FA34A0FA309FFA2E9DFA2C9BFA2A97F92696F92494F92191F91F8FF91D8D
          F91E8EFB1779E6002C8F0028947FB8EC60C4FF49B6FD49B4FC46B2FC44AFFC41
          ADFC3EABFC3CA8FC3AA6FA37A4FA34A2FA329FFA2F9DFA2D9BFA2A98FA2796F9
          2594F92391FA208FF91F8FFB187AE7012E95002A9880BBEC64C6FF4CB9FD4CB7
          FD4AB5FC48B3FC44B1FC42AEFC3FACFC3DAAFC3BA7FA37A5FA35A3FA33A0FA30
          9EFA2D9CFA2B99FA2897F92695F92493FA2192FB197CE7013098002D9C83BDED
          68C9FF52BCFD50BBFD4DB9FD4BB6FD49B4FC45B2FC43AFFC41ADFC3EABFC3BA8
          FA39A6FA36A4FA34A2FA309FFA2E9DFA2C9BFA2A98F92696F92596FB1C7FE803
          339D0030A183BFED6ACCFF56C0FD53BEFD51BCFD4EBAFD4CB7FD49B4FC46B2FC
          44B1FC42ADFC3EABFC3CA8FC3AA6FA37A4FA34A2FA32A0FA2F9EFA2D9BFA2B98
          FA2797FB1C81E80236A10032A589C3EE69CDFF57C3FD56C0FD54C0FD52BCFD50
          BAFD4CB9FD4AB5FC48B3FC45B1FC42AEFC3FACFC3DAAFC3BA7FA37A5FA35A3FA
          329FFA2D9DFA299AFA2F9CFC3E93EB0036A50035A99FCBEF9DDFFF6FCEFD60C7
          FD53C0FD52BFFD50BCFD4FBAFD4CB8FD4AB5FD48B3FC44B1FC42AEFC40ACFC3B
          AAFC39A7FA34A4FA39A5FA49ABFC63B6FD78C1FF5BA3EC003AA90037AD9ECBF1
          A1E3FF92DAFE93DAFE8FD9FE7CD1FE70CAFD60C3FD5DC0FD59BFFD57BCFD54BA
          FD51B8FD4EB5FD60BAFD64BDFD6FBFFD7CC5FD78C3FD73BFFD74C0FF59A4ED00
          3BAD0039B0A0CDF0A3E5FF93DEFE91DBFE91DAFE8FD9FE90D8FE8DD5FE8CD4FE
          8BD3FE89D1FE88D1FE85CDFE84CDFE81CAFE7FC9FE7BC6FE78C4FE77C3FD75C1
          FD76C3FF5CA6EE003DB0003EB7A1CEF1A6E7FF95DEFE94DEFE93DCFE90DAFE8E
          D9FE8CD7FE8BD4FE88D2FE87D1FE85D0FE83CFFE81CCFE7FCBFE7EC9FE7CC7FE
          7AC5FE78C4FE77C2FE77C4FE5DA9F00041B70040BBA2D1F2A7E9FF97E0FE96E0
          FE95DFFE93DCFE93DAFE9DE1FF9BDEFF99DDFF98DCFF97DBFF95D8FF93D7FF91
          D6FF90D5FF8ED3FF8BD2FF8ACEFF88CDFF8BD0FF6BB2F20043BC0044BEA3D2F3
          A9EBFF9AE2FE99E2FE97E0FE94E0FEA5E7FFAAD5F79BCBF39CCAF49BCBF49BC9
          F49ACAF499C9F497C6F495C5F496C5F395C4F395C5F394C4F396C6F3669EE400
          4AC00046C6A4D4F4ABEDFF9CE6FE9CE4FE99E2FE9BE4FF73BFF1003CC10047C5
          0047C50047C50047C50047C50047C50048C50048C50048C50048C50048C50048
          C50048C6004CC7FFFFFF0049C9A4D4F5ADF0FF9FE7FE9DE7FE9BE3FE9EE6FF7B
          C5F3004BC9FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF004DCEACDCF6C5F9FFAEF0FFADEE
          FFABEDFFACEFFF8ACEF5004FCEFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF0155D45397E6
          ACDDF8A5D8F7A5D7F7A4D5F7A8D9F85195E60155D4FFFFFFFFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
          FFFFFFFFFF0159D90055D70054D70054D70055D70055D7015AD9FFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF}
        ParentShowHint = False
        ShowHint = True
        TabOrder = 1
        OnClick = JvBitBtn1Click
      end
      object Button2: TButton
        Left = 435
        Top = 10
        Width = 75
        Height = 25
        Caption = 'Check'
        TabOrder = 2
        OnClick = btnCheckClick
      end
    end
  end
  object JvOpenDialog1: TJvOpenDialog
    Filter = 'CSV|*.CSV'
    Height = 0
    Width = 0
    Left = 80
    Top = 192
  end
  object srcWIP: TJvDataSource
    OnDataSetScrolled = srcWIPDataSetScrolled
    Left = 786
    Top = 454
  end
end
