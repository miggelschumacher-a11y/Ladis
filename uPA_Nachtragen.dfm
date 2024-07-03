object PA_NachtragenForm: TPA_NachtragenForm
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'PA nachtragen'
  ClientHeight = 656
  ClientWidth = 438
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object JvPanel1: TJvPanel
    AlignWithMargins = True
    Left = 10
    Top = 0
    Width = 418
    Height = 646
    Margins.Left = 10
    Margins.Top = 0
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    ExplicitLeft = 0
    ExplicitWidth = 414
    object Label1: TLabel
      Left = 0
      Top = 39
      Width = 10
      Height = 13
      Caption = 'PI'
    end
    object btnSave: TSpeedButton
      Left = 0
      Top = 621
      Width = 121
      Height = 22
      Caption = 'Eintragen'
      Enabled = False
      OnClick = btnSaveClick
    end
    object Label2: TLabel
      Left = 0
      Top = 16
      Width = 30
      Height = 13
      Caption = 'Archiv'
    end
    object edPI: TJvEdit
      Left = 32
      Top = 35
      Width = 121
      Height = 21
      Enabled = False
      MaxLength = 10
      TabOrder = 0
      OnKeyDown = edPIKeyDown
      NumbersOnly = True
    end
    object grdPA: TJvDBUltimGrid
      Left = 0
      Top = 57
      Width = 417
      Height = 562
      DataSource = srcPA
      Enabled = False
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
          FieldName = 'LfdNr'
          ReadOnly = True
          Width = 32
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'PruefauftragPA'
          PopupMenu = PopupMenu1
          Title.Caption = 'Pr'#252'fautrag-PA'
          Width = 75
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'PruefPA'
          Title.Caption = 'Pr'#252'f-PA'
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'FaktuPA'
          ReadOnly = True
          Title.Caption = 'Faktu-PA'
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'RechNr'
          ReadOnly = True
          Title.Caption = 'RG-Nr'
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'FaktuKundeNr'
          ReadOnly = True
          Title.Caption = 'Faktu-Kd-Nr'
          Visible = True
        end>
    end
    object edArchiv: TJvEdit
      Left = 32
      Top = 12
      Width = 121
      Height = 21
      TabOrder = 2
      OnKeyDown = edArchivKeyDown
    end
  end
  object srcPA: TJvDataSource
    Left = 88
    Top = 88
  end
  object PopupMenu1: TPopupMenu
    Left = 160
    Top = 144
    object AlledieseNummer1: TMenuItem
      Caption = 'Alle diese Nummer'
      OnClick = AlledieseNummer1Click
    end
  end
end
