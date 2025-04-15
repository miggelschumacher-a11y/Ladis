object MainForm: TMainForm
  Left = 0
  Top = 0
  Caption = 'TCP/IP-Server'
  ClientHeight = 492
  ClientWidth = 1056
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  PixelsPerInch = 96
  TextHeight = 13
  object pnProbe: TJvPanel
    AlignWithMargins = True
    Left = 10
    Top = 0
    Width = 1036
    Height = 482
    Margins.Left = 10
    Margins.Top = 0
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object StatusBar: TJvStatusBar
      Left = 0
      Top = 463
      Width = 1036
      Height = 19
      Panels = <
        item
          Width = 120
        end
        item
          Width = 80
        end>
    end
    object JvPanel1: TJvPanel
      Left = 0
      Top = 0
      Width = 504
      Height = 463
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 1
      object Memo1: TMemo
        AlignWithMargins = True
        Left = 0
        Top = 0
        Width = 501
        Height = 463
        Margins.Left = 0
        Margins.Top = 0
        Margins.Bottom = 0
        Align = alClient
        Lines.Strings = (
          'Memo1')
        ReadOnly = True
        ScrollBars = ssBoth
        TabOrder = 0
      end
    end
    object JvPanel2: TJvPanel
      Left = 504
      Top = 0
      Width = 532
      Height = 463
      Align = alRight
      BevelOuter = bvNone
      TabOrder = 2
      object JvPanel3: TJvPanel
        AlignWithMargins = True
        Left = 0
        Top = 41
        Width = 532
        Height = 422
        Margins.Left = 0
        Margins.Top = 0
        Margins.Right = 0
        Margins.Bottom = 0
        Align = alClient
        BevelOuter = bvNone
        TabOrder = 0
        object JvDBNavigator1: TJvDBNavigator
          Left = 0
          Top = 0
          Width = 532
          Height = 422
          DataSource = srcClient
          VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast]
          Align = alClient
          Kind = dbnHorizontal
          TabOrder = 0
        end
        object JvDBUltimGrid1: TJvDBUltimGrid
          Left = 0
          Top = 0
          Width = 532
          Height = 422
          Align = alClient
          BorderStyle = bsNone
          DataSource = srcClient
          Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgConfirmDelete, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
          TabOrder = 1
          TitleFont.Charset = DEFAULT_CHARSET
          TitleFont.Color = clWindowText
          TitleFont.Height = -11
          TitleFont.Name = 'Tahoma'
          TitleFont.Style = []
          BevelInner = bvNone
          SelectColumnsDialogStrings.Caption = 'Select columns'
          SelectColumnsDialogStrings.OK = '&OK'
          SelectColumnsDialogStrings.NoSelectionWarning = 'At least one column must be visible!'
          EditControls = <>
          RowsHeight = 17
          TitleRowHeight = 17
          Columns = <
            item
              Expanded = False
              FieldName = 'IP'
              Width = 100
              Visible = True
            end
            item
              Expanded = False
              FieldName = 'Vorname'
              Width = 80
              Visible = True
            end
            item
              Expanded = False
              FieldName = 'Nachname'
              Width = 100
              Visible = True
            end
            item
              Expanded = False
              FieldName = 'EingetragenAm'
              Title.Caption = 'Eingetragen am'
              Width = 110
              Visible = True
            end
            item
              Expanded = False
              Visible = True
            end
            item
              Expanded = False
              FieldName = 'PC_NR'
              Title.Caption = 'PC-Nr'
              Width = 35
              Visible = True
            end>
        end
      end
      object JvPanel4: TJvPanel
        AlignWithMargins = True
        Left = 0
        Top = 0
        Width = 532
        Height = 41
        Margins.Left = 0
        Margins.Top = 0
        Margins.Right = 0
        Margins.Bottom = 0
        Align = alTop
        BevelOuter = bvNone
        TabOrder = 1
        object Label1: TLabel
          Left = 8
          Top = 14
          Width = 56
          Height = 13
          Caption = 'PC-Nr-Filter'
        end
        object cmbPcNr: TJvComboBox
          Left = 70
          Top = 11
          Width = 67
          Height = 21
          Style = csDropDownList
          TabOrder = 0
          OnChange = cmbPcNrChange
        end
      end
    end
  end
  object srcClient: TJvDataSource
    Left = 824
    Top = 176
  end
  object Timer1: TTimer
    OnTimer = Timer1Timer
    Left = 224
    Top = 248
  end
end
