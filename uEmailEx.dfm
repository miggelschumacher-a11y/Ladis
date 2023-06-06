object EmailExForm: TEmailExForm
  Left = 0
  Top = 0
  Caption = 'Email'
  ClientHeight = 575
  ClientWidth = 547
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
  OnDestroy = FormDestroy
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object JvPanel1: TJvPanel
    AlignWithMargins = True
    Left = 10
    Top = 0
    Width = 527
    Height = 565
    Margins.Left = 10
    Margins.Top = 0
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    ExplicitWidth = 377
    object pnMiddle: TJvPanel
      Left = 0
      Top = 0
      Width = 527
      Height = 540
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 0
      ExplicitWidth = 377
      object grdEmail: TJvDBUltimGrid
        Left = 0
        Top = 41
        Width = 527
        Height = 499
        Align = alClient
        BorderStyle = bsNone
        DataSource = srcEmail
        TabOrder = 0
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -11
        TitleFont.Name = 'Tahoma'
        TitleFont.Style = []
        OnDrawColumnCell = grdEmailDrawColumnCell
        AutoAppend = False
        BevelInner = bvNone
        SelectColumnsDialogStrings.Caption = 'Select columns'
        SelectColumnsDialogStrings.OK = '&OK'
        SelectColumnsDialogStrings.NoSelectionWarning = 'At least one column must be visible!'
        CanDelete = False
        EditControls = <>
        RowsHeight = 17
        TitleRowHeight = 17
        OnCheckIfBooleanField = grdEmailCheckIfBooleanField
        Columns = <
          item
            Expanded = False
            FieldName = 'Email'
            Title.Caption = 'Email-Adresse'
            Width = 300
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'EmailTyp'
            Title.Caption = 'Kategorie'
            Width = 140
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'Aktiv'
            Width = 32
            Visible = True
          end>
      end
      object JvPanel2: TJvPanel
        Left = 0
        Top = 0
        Width = 527
        Height = 41
        Align = alTop
        BevelOuter = bvNone
        TabOrder = 1
        ExplicitLeft = 272
        ExplicitTop = 272
        ExplicitWidth = 185
        object Label1: TLabel
          Left = 8
          Top = 14
          Width = 98
          Height = 13
          Caption = 'Email-Adresse filtern'
        end
        object Label2: TLabel
          Left = 263
          Top = 14
          Width = 77
          Height = 13
          Caption = 'Kategorie filtern'
        end
        object cmbEmail: TJvComboBox
          Left = 112
          Top = 11
          Width = 145
          Height = 21
          Style = csDropDownList
          TabOrder = 0
          OnChange = cmbEmailChange
          Items.Strings = (
            '')
        end
        object cmbKategorie: TJvComboBox
          Left = 343
          Top = 11
          Width = 145
          Height = 21
          Style = csDropDownList
          TabOrder = 1
          OnChange = cmbEmailChange
        end
      end
    end
    object JvDBNavigator1: TJvDBNavigator
      Left = 0
      Top = 540
      Width = 527
      Height = 25
      DataSource = srcEmail
      Align = alBottom
      Kind = dbnHorizontal
      TabOrder = 1
      BeforeAction = JvDBNavigator1BeforeAction
      ExplicitWidth = 377
    end
  end
  object srcEmail: TJvDataSource
    Left = 72
    Top = 128
  end
end
