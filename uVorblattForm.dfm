object VorblattForm: TVorblattForm
  Left = 0
  Top = 0
  Caption = 'Vorbl'#228'tter'
  ClientHeight = 576
  ClientWidth = 636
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
    Width = 616
    Height = 566
    Margins.Left = 10
    Margins.Top = 0
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object pnTop: TJvPanel
      AlignWithMargins = True
      Left = 0
      Top = 0
      Width = 616
      Height = 81
      Margins.Left = 0
      Margins.Top = 0
      Margins.Right = 0
      Margins.Bottom = 0
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 0
      object JvPanel3: TJvPanel
        Left = 0
        Top = 0
        Width = 616
        Height = 81
        Margins.Left = 0
        Margins.Top = 0
        Margins.Right = 0
        Margins.Bottom = 0
        Align = alTop
        BevelOuter = bvNone
        TabOrder = 0
      end
    end
    object JvPanel2: TJvPanel
      AlignWithMargins = True
      Left = 0
      Top = 81
      Width = 616
      Height = 455
      Margins.Left = 0
      Margins.Top = 0
      Margins.Right = 0
      Margins.Bottom = 0
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 1
      object grdVorblatt: TJvDBUltimGrid
        Left = 0
        Top = 0
        Width = 616
        Height = 232
        Align = alClient
        BorderStyle = bsNone
        DataSource = srcVorblatt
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
        Top = 430
        Width = 616
        Height = 25
        DataSource = srcVorblatt
        VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast, nbEdit, nbPost, nbCancel]
        Align = alBottom
        Kind = dbnHorizontal
        TabOrder = 1
      end
      object imgVorblatt: TJvDBImage
        Left = 0
        Top = 232
        Width = 616
        Height = 198
        Align = alBottom
        DataField = 'VorblattImg'
        DataSource = srcVorblatt
        TabOrder = 2
        OnGetGraphicClass = imgVorblattGetGraphicClass
      end
    end
    object pnBottom: TJvPanel
      Left = 0
      Top = 536
      Width = 616
      Height = 30
      Margins.Left = 0
      Margins.Top = 0
      Margins.Right = 0
      Margins.Bottom = 0
      Align = alBottom
      BevelOuter = bvNone
      TabOrder = 2
      object btnOk: TButton
        Left = 280
        Top = 4
        Width = 75
        Height = 25
        Caption = 'Ok'
        TabOrder = 0
      end
    end
  end
  object srcVorblatt: TJvDataSource
    OnStateChange = srcVorblattStateChange
    Left = 112
    Top = 136
  end
end
