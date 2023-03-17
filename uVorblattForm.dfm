object VorblattForm: TVorblattForm
  Left = 0
  Top = 0
  Caption = 'Vorbl'#228'tter'
  ClientHeight = 576
  ClientWidth = 1174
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
    Width = 1154
    Height = 566
    Margins.Left = 10
    Margins.Top = 0
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object Panel1: TJvPanel
      AlignWithMargins = True
      Left = 598
      Top = 0
      Width = 556
      Height = 536
      Margins.Left = 5
      Margins.Top = 0
      Margins.Right = 0
      Margins.Bottom = 0
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 0
      object lbZugewiesen: TLabel
        AlignWithMargins = True
        Left = 3
        Top = 3
        Width = 550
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
        Width = 556
        Height = 501
        Margins.Left = 0
        Margins.Top = 0
        Margins.Right = 0
        Margins.Bottom = 0
        Align = alClient
        BevelOuter = bvNone
        TabOrder = 0
        object JvDBNavigator1: TJvDBNavigator
          Left = 0
          Top = 476
          Width = 556
          Height = 25
          DataSource = srcZugewiesen
          VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast]
          Align = alBottom
          Kind = dbnHorizontal
          TabOrder = 0
        end
        object grdZugewiesen: TJvDBUltimGrid
          Left = 0
          Top = 0
          Width = 556
          Height = 476
          Hint = 'Doppelklick '#246'ffnet Analyse'
          Align = alClient
          BorderStyle = bsNone
          DataSource = srcZugewiesen
          Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgConfirmDelete, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
          ParentShowHint = False
          ReadOnly = True
          ShowHint = True
          TabOrder = 1
          TitleFont.Charset = DEFAULT_CHARSET
          TitleFont.Color = clWindowText
          TitleFont.Height = -11
          TitleFont.Name = 'Tahoma'
          TitleFont.Style = []
          OnDblClick = grdZugewiesenDblClick
          AutoAppend = False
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
              FieldName = 'AnalyseNr'
              Title.Caption = 'Analyse-Nr'
              Visible = True
            end
            item
              Expanded = False
              FieldName = 'Oberbegriff'
              Title.Caption = 'Analyse-Name'
              Width = 400
              Visible = True
            end>
        end
      end
    end
    object pnLeft: TJvPanel
      AlignWithMargins = True
      Left = 0
      Top = 0
      Width = 593
      Height = 536
      Margins.Left = 0
      Margins.Top = 0
      Margins.Right = 0
      Margins.Bottom = 0
      Align = alLeft
      BevelOuter = bvNone
      TabOrder = 1
      object Label28: TLabel
        AlignWithMargins = True
        Left = 3
        Top = 3
        Width = 587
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
        ExplicitWidth = 367
      end
      object pnZurVerfuegung: TJvPanel
        AlignWithMargins = True
        Left = 0
        Top = 35
        Width = 593
        Height = 501
        Margins.Left = 0
        Margins.Top = 0
        Margins.Right = 0
        Margins.Bottom = 0
        Align = alClient
        BevelOuter = bvNone
        TabOrder = 0
        object grdVorblatt: TJvDBUltimGrid
          Left = 0
          Top = 0
          Width = 593
          Height = 230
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
          OnEditButtonClick = grdVorblattEditButtonClick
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
              ButtonStyle = cbsEllipsis
              Expanded = False
              FieldName = 'name'
              Title.Caption = 'Bezeichnung'
              Width = 380
              Visible = True
            end
            item
              Expanded = False
              FieldName = 'Kategorie'
              Width = 170
              Visible = True
            end>
        end
        object navVorblatt: TJvDBNavigator
          Left = 0
          Top = 476
          Width = 593
          Height = 25
          DataSource = srcZurverfuegungVorblatt
          VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast, nbEdit, nbPost, nbCancel]
          Align = alBottom
          Kind = dbnHorizontal
          TabOrder = 1
        end
        object imgVorblatt: TJvDBImage
          AlignWithMargins = True
          Left = 0
          Top = 235
          Width = 577
          Height = 236
          Margins.Left = 0
          Margins.Top = 5
          Margins.Right = 16
          Margins.Bottom = 5
          Align = alBottom
          BorderStyle = bsNone
          DataField = 'VorblattImg'
          DataSource = srcZurverfuegungVorblatt
          TabOrder = 2
          Visible = False
          OnGetGraphicClass = imgVorblattGetGraphicClass
        end
      end
    end
    object pnBottom: TJvPanel
      Left = 0
      Top = 536
      Width = 1154
      Height = 30
      Margins.Left = 0
      Margins.Top = 0
      Margins.Right = 0
      Margins.Bottom = 0
      Align = alBottom
      BevelOuter = bvNone
      TabOrder = 2
      object pnOkButton: TJvPanel
        AlignWithMargins = True
        Left = 0
        Top = 0
        Width = 505
        Height = 30
        Margins.Left = 0
        Margins.Top = 0
        Margins.Right = 0
        Margins.Bottom = 0
        Align = alLeft
        BevelOuter = bvNone
        TabOrder = 0
        object btnOk: TButton
          Left = 238
          Top = 3
          Width = 75
          Height = 25
          Caption = 'Ok'
          TabOrder = 0
          OnClick = btnOkClick
        end
      end
    end
  end
  object srcZurverfuegungVorblatt: TJvDataSource
    OnDataChange = srcZurverfuegungVorblattDataChange
    OnRecordChanged = srcZurverfuegungVorblattRecordChanged
    Left = 112
    Top = 136
  end
  object srcZugewiesen: TJvDataSource
    Left = 744
    Top = 224
  end
  object dlgOpen: TOpenDialog
    Left = 152
    Top = 232
  end
end
