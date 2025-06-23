object PrognosePI_ListForm: TPrognosePI_ListForm
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu, biMinimize]
  BorderStyle = bsSingle
  Caption = 'Prognose f'#252'r PI'
  ClientHeight = 433
  ClientWidth = 279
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
  PixelsPerInch = 96
  TextHeight = 13
  object JvPanel1: TJvPanel
    AlignWithMargins = True
    Left = 10
    Top = 0
    Width = 259
    Height = 433
    Margins.Left = 10
    Margins.Top = 0
    Margins.Right = 10
    Margins.Bottom = 0
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    ExplicitLeft = 80
    ExplicitTop = 256
    ExplicitWidth = 1272
    ExplicitHeight = 675
    object pnProbe: TJvPanel
      AlignWithMargins = True
      Left = 0
      Top = 0
      Width = 259
      Height = 400
      Margins.Left = 0
      Margins.Top = 0
      Margins.Right = 0
      Margins.Bottom = 0
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 0
      ExplicitWidth = 1272
      ExplicitHeight = 185
      object JvDBUltimGrid1: TJvDBUltimGrid
        Left = 0
        Top = 0
        Width = 259
        Height = 375
        Align = alClient
        BorderStyle = bsNone
        DataSource = srcPI
        TabOrder = 0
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
            FieldName = 'PI'
            Width = 100
            Visible = True
          end>
      end
      object JvDBNavigator1: TJvDBNavigator
        Left = 0
        Top = 375
        Width = 259
        Height = 25
        DataSource = srcPI
        VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast, nbInsert, nbDelete, nbEdit, nbPost, nbCancel]
        Align = alBottom
        Kind = dbnHorizontal
        TabOrder = 1
        ExplicitLeft = 24
        ExplicitTop = 272
        ExplicitWidth = 240
      end
    end
    object pnErgebnis: TJvPanel
      AlignWithMargins = True
      Left = 0
      Top = 400
      Width = 259
      Height = 33
      Margins.Left = 0
      Margins.Top = 0
      Margins.Right = 0
      Margins.Bottom = 0
      Align = alBottom
      BevelOuter = bvNone
      TabOrder = 1
      ExplicitTop = 399
      ExplicitWidth = 212
      object Button1: TButton
        Left = 77
        Top = 4
        Width = 105
        Height = 25
        Caption = 'Prognose erstellen'
        Enabled = False
        TabOrder = 0
        OnClick = Button1Click
      end
    end
  end
  object cdsPI: TClientDataSet
    Aggregates = <>
    FieldDefs = <>
    IndexDefs = <
      item
        Name = 'cdsPIIndex1'
        Fields = 'PI'
        Options = [ixPrimary, ixUnique]
      end>
    Params = <>
    StoreDefs = True
    AfterInsert = cdsPIAfterInsert
    AfterDelete = cdsPIAfterDelete
    Left = 88
    Top = 32
    object cdsPIPI: TStringField
      FieldName = 'PI'
      Size = 12
    end
  end
  object srcPI: TJvDataSource
    DataSet = cdsPI
    Left = 168
    Top = 32
  end
end
