object A_VersionProbenAnalyseForm: TA_VersionProbenAnalyseForm
  Left = 0
  Top = 0
  Caption = 'A_VersionProbenAnalyseForm'
  ClientHeight = 560
  ClientWidth = 946
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poDesktopCenter
  OnClose = FormClose
  OnCloseQuery = FormCloseQuery
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnShow = FormShow
  TextHeight = 15
  object JvPanel1: TJvPanel
    AlignWithMargins = True
    Left = 10
    Top = 3
    Width = 926
    Height = 547
    Margins.Left = 10
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object JvPanel2: TJvPanel
      Left = 0
      Top = 0
      Width = 926
      Height = 33
      Margins.Left = 10
      Margins.Right = 10
      Margins.Bottom = 10
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 0
      object chkFreitext: TJvCheckBox
        Left = 0
        Top = 10
        Width = 59
        Height = 17
        Caption = 'Freitext'
        TabOrder = 0
        OnClick = chkFreitextClick
        LinkedControls = <>
      end
      object pnVorlage: TJvPanel
        Left = 78
        Top = 4
        Width = 336
        Height = 28
        BevelOuter = bvNone
        TabOrder = 1
        object Label2: TLabel
          Left = 0
          Top = 7
          Width = 181
          Height = 15
          Caption = 'A-Version-Text aus Vorlage w'#228'hlen'
        end
        object edAuswahl: TJvEdit
          Left = 183
          Top = 1
          Width = 67
          Height = 23
          MaxLength = 5
          TabOrder = 0
          Text = ''
          OnExit = edAuswahlExit
          NumbersOnly = True
        end
        object Button1: TButton
          Left = 253
          Top = 1
          Width = 75
          Height = 23
          Caption = 'Ausw'#228'hlen'
          TabOrder = 1
          OnClick = Button1Click
        end
      end
    end
    object JvPanel3: TJvPanel
      Left = 0
      Top = 33
      Width = 926
      Height = 469
      Margins.Left = 10
      Margins.Right = 10
      Margins.Bottom = 10
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 1
      object JvPanel4: TJvPanel
        Left = 0
        Top = 0
        Width = 926
        Height = 225
        Align = alTop
        BevelOuter = bvNone
        TabOrder = 0
        object Label3: TLabel
          Left = 0
          Top = 0
          Width = 926
          Height = 21
          Align = alTop
          Alignment = taCenter
          Caption = 'Deutsch'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -16
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          ExplicitWidth = 56
        end
        object mmDE: TDBMemo
          Left = 0
          Top = 21
          Width = 926
          Height = 204
          Margins.Top = 0
          Align = alClient
          BevelInner = bvNone
          BevelOuter = bvNone
          BorderStyle = bsNone
          DataField = 'InhaltDE'
          DataSource = srcA_VersionProbenAnalyse
          TabOrder = 0
        end
      end
      object JvPanel5: TJvPanel
        Left = 0
        Top = 230
        Width = 926
        Height = 239
        Align = alClient
        BevelOuter = bvNone
        TabOrder = 1
        object Label1: TLabel
          Left = 0
          Top = 0
          Width = 926
          Height = 21
          Align = alTop
          Alignment = taCenter
          Caption = 'Englisch'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -16
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          ExplicitWidth = 57
        end
        object mmEN: TDBMemo
          Left = 0
          Top = 21
          Width = 926
          Height = 218
          Align = alClient
          BevelInner = bvNone
          BevelOuter = bvNone
          BorderStyle = bsNone
          DataField = 'InhaltEN'
          DataSource = srcA_VersionProbenAnalyse
          TabOrder = 0
        end
      end
      object JvxSplitter1: TJvxSplitter
        Left = 0
        Top = 225
        Width = 926
        Height = 5
        ControlFirst = JvPanel4
        ControlSecond = JvPanel5
        Align = alTop
      end
    end
    object RelativePanel1: TRelativePanel
      Left = 0
      Top = 502
      Width = 926
      Height = 45
      ControlCollection = <
        item
          Control = JvPanel6
          AlignBottomWithPanel = False
          AlignHorizontalCenterWithPanel = True
          AlignLeftWithPanel = False
          AlignRightWithPanel = False
          AlignTopWithPanel = False
          AlignVerticalCenterWithPanel = True
        end>
      Align = alBottom
      BevelOuter = bvNone
      TabOrder = 2
      DesignSize = (
        926
        45)
      object JvPanel6: TJvPanel
        Left = 382
        Top = 8
        Width = 162
        Height = 28
        Anchors = []
        BevelOuter = bvNone
        TabOrder = 0
        object btnSpeichern: TButton
          Left = 2
          Top = 1
          Width = 75
          Height = 24
          Caption = 'Speichern'
          TabOrder = 0
          OnClick = btnSpeichernClick
        end
        object btnVerwerfen: TButton
          Left = 83
          Top = 1
          Width = 75
          Height = 24
          Caption = 'Verwerfen'
          TabOrder = 1
          OnClick = btnVerwerfenClick
        end
      end
    end
  end
  object srcA_VersionProbenAnalyse: TJvDataSource
    OnStateChange = srcA_VersionProbenAnalyseStateChange
    Left = 226
    Top = 292
  end
end
