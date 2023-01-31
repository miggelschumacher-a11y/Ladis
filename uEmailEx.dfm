object EmailExForm: TEmailExForm
  Left = 0
  Top = 0
  Caption = 'Email'
  ClientHeight = 575
  ClientWidth = 397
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
    Width = 377
    Height = 565
    Margins.Left = 10
    Margins.Top = 0
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    ExplicitWidth = 1036
    object pnMiddle: TJvPanel
      Left = 0
      Top = 0
      Width = 377
      Height = 540
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 0
      ExplicitTop = 41
      ExplicitWidth = 1036
      ExplicitHeight = 458
      object grdEmail: TJvDBUltimGrid
        Left = 0
        Top = 0
        Width = 377
        Height = 540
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
            FieldName = 'Aktiv'
            Width = 32
            Visible = True
          end>
      end
    end
    object JvDBNavigator1: TJvDBNavigator
      Left = 0
      Top = 540
      Width = 377
      Height = 25
      DataSource = srcEmail
      Align = alBottom
      Kind = dbnHorizontal
      TabOrder = 1
      BeforeAction = JvDBNavigator1BeforeAction
      ExplicitTop = 499
      ExplicitWidth = 1036
    end
  end
  object srcEmail: TJvDataSource
    OnActiveChanged = srcEmailActiveChanged
    Left = 72
    Top = 128
  end
end
