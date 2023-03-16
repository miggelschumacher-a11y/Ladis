object VorblattForm: TVorblattForm
  Left = 0
  Top = 0
  Caption = 'Vorbl'#228'tter'
  ClientHeight = 576
  ClientWidth = 1013
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  OnClose = FormClose
  OnCreate = FormCreate
  OnResize = FormResize
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object JvPanel1: TJvPanel
    AlignWithMargins = True
    Left = 10
    Top = 0
    Width = 993
    Height = 566
    Margins.Left = 10
    Margins.Top = 0
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    ExplicitWidth = 616
    object Panel1: TJvPanel
      AlignWithMargins = True
      Left = 486
      Top = 0
      Width = 507
      Height = 536
      Margins.Left = 5
      Margins.Top = 0
      Margins.Right = 0
      Margins.Bottom = 0
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 0
      ExplicitLeft = 0
      ExplicitWidth = 616
      ExplicitHeight = 81
      object lbZugewiesen: TLabel
        AlignWithMargins = True
        Left = 3
        Top = 3
        Width = 501
        Height = 29
        Align = alTop
        Alignment = taCenter
        Caption = 'Dem Vorblatt zugewiesene Analysen'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -24
        Font.Name = 'MS Sans Serif'
        Font.Style = []
        ParentFont = False
        ExplicitWidth = 391
      end
      object pnZugewiesen: TJvPanel
        AlignWithMargins = True
        Left = 0
        Top = 35
        Width = 507
        Height = 501
        Margins.Left = 0
        Margins.Top = 0
        Margins.Right = 0
        Margins.Bottom = 0
        Align = alClient
        BevelOuter = bvNone
        TabOrder = 0
        ExplicitLeft = 344
        ExplicitTop = 360
        ExplicitWidth = 659
        ExplicitHeight = 185
        object JvDBNavigator1: TJvDBNavigator
          Left = 0
          Top = 476
          Width = 507
          Height = 25
          DataSource = srcZugewiesen
          VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast]
          Align = alBottom
          Kind = dbnHorizontal
          TabOrder = 0
          ExplicitTop = 362
        end
        object JvDBUltimGrid1: TJvDBUltimGrid
          Left = 0
          Top = 0
          Width = 507
          Height = 476
          Align = alClient
          BorderStyle = bsNone
          DataSource = srcZugewiesen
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
        end
      end
    end
    object pnLeft: TJvPanel
      AlignWithMargins = True
      Left = 0
      Top = 0
      Width = 481
      Height = 536
      Margins.Left = 0
      Margins.Top = 0
      Margins.Right = 0
      Margins.Bottom = 0
      Align = alLeft
      BevelOuter = bvNone
      TabOrder = 1
      ExplicitTop = 81
      ExplicitHeight = 455
      object Label28: TLabel
        AlignWithMargins = True
        Left = 3
        Top = 3
        Width = 475
        Height = 29
        Align = alTop
        Alignment = taCenter
        Caption = 'Zur Verf'#252'gung stehende Vorbl'#228'tter'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -24
        Font.Name = 'MS Sans Serif'
        Font.Style = []
        ParentFont = False
        ExplicitLeft = 0
        ExplicitTop = 0
        ExplicitWidth = 367
      end
      object pnZurVerfuegung: TJvPanel
        AlignWithMargins = True
        Left = 0
        Top = 35
        Width = 481
        Height = 501
        Margins.Left = 0
        Margins.Top = 0
        Margins.Right = 0
        Margins.Bottom = 0
        Align = alClient
        BevelOuter = bvNone
        TabOrder = 0
        ExplicitLeft = 481
        ExplicitTop = 81
        ExplicitWidth = 659
        ExplicitHeight = 455
        object grdVorblatt: TJvDBUltimGrid
          Left = 0
          Top = 0
          Width = 481
          Height = 240
          Align = alClient
          BorderStyle = bsNone
          DataSource = srcZurverfuegungVorblatt
          TabOrder = 0
          TitleFont.Charset = DEFAULT_CHARSET
          TitleFont.Color = clWindowText
          TitleFont.Height = -11
          TitleFont.Name = 'Tahoma'
          TitleFont.Style = []
          OnDrawColumnCell = grdVorblattDrawColumnCell
          AutoAppend = False
          BevelInner = bvNone
          SelectColumnsDialogStrings.Caption = 'Select columns'
          SelectColumnsDialogStrings.OK = '&OK'
          SelectColumnsDialogStrings.NoSelectionWarning = 'At least one column must be visible!'
          CanDelete = False
          EditControls = <>
          RowsHeight = 17
          TitleRowHeight = 17
          Columns = <
            item
              Expanded = False
              FieldName = 'name'
              Title.Caption = 'Bezeichnung'
              Width = 400
              Visible = True
            end>
        end
        object navVorblatt: TJvDBNavigator
          Left = 0
          Top = 476
          Width = 481
          Height = 25
          DataSource = srcZurverfuegungVorblatt
          VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast, nbEdit, nbPost, nbCancel]
          Align = alBottom
          Kind = dbnHorizontal
          TabOrder = 1
          ExplicitTop = 430
          ExplicitWidth = 659
        end
        object imgVorblatt: TJvDBImage
          Left = 0
          Top = 240
          Width = 481
          Height = 236
          Align = alBottom
          BorderStyle = bsNone
          DataField = 'VorblattImg'
          DataSource = srcZurverfuegungVorblatt
          TabOrder = 2
          OnGetGraphicClass = imgVorblattGetGraphicClass
        end
      end
    end
    object pnBottom: TJvPanel
      Left = 0
      Top = 536
      Width = 993
      Height = 30
      Margins.Left = 0
      Margins.Top = 0
      Margins.Right = 0
      Margins.Bottom = 0
      Align = alBottom
      BevelOuter = bvNone
      TabOrder = 2
      ExplicitWidth = 481
      object btnOk: TButton
        Left = 200
        Top = 3
        Width = 75
        Height = 25
        Caption = 'Ok'
        TabOrder = 0
      end
    end
  end
  object srcZurverfuegungVorblatt: TJvDataSource
    OnStateChange = srcZurverfuegungVorblattStateChange
    Left = 112
    Top = 136
  end
  object srcZugewiesen: TJvDataSource
    Left = 744
    Top = 224
  end
end
