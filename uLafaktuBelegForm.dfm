object LafaktuBelegForm: TLafaktuBelegForm
  Left = 0
  Top = 0
  Caption = 'Rechnungen und Gutschriften'
  ClientHeight = 640
  ClientWidth = 560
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
  PixelsPerInch = 96
  TextHeight = 13
  object JvPanel1: TJvPanel
    AlignWithMargins = True
    Left = 10
    Top = 0
    Width = 540
    Height = 630
    Margins.Left = 10
    Margins.Top = 0
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    ExplicitLeft = 304
    ExplicitTop = 192
    ExplicitWidth = 185
    ExplicitHeight = 41
    object JvPanel2: TJvPanel
      Left = 0
      Top = 0
      Width = 540
      Height = 41
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 0
      ExplicitTop = -6
    end
    object JvPanel4: TJvPanel
      Left = 0
      Top = 41
      Width = 540
      Height = 589
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 1
      ExplicitLeft = 344
      ExplicitTop = 120
      ExplicitWidth = 185
      ExplicitHeight = 41
      object JvTabControl1: TJvTabControl
        Left = 0
        Top = 0
        Width = 540
        Height = 589
        Align = alClient
        TabOrder = 0
        Tabs.Strings = (
          'Rechnungen'
          'Gutschriften')
        TabIndex = 0
        ExplicitLeft = 272
        ExplicitTop = 224
        ExplicitWidth = 289
        ExplicitHeight = 193
        object grdKopf: TJvDBUltimGrid
          AlignWithMargins = True
          Left = 7
          Top = 27
          Width = 526
          Height = 555
          Align = alClient
          BorderStyle = bsNone
          DataSource = srcKopf
          Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgConfirmDelete, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
          ReadOnly = True
          TabOrder = 0
          TitleFont.Charset = DEFAULT_CHARSET
          TitleFont.Color = clWindowText
          TitleFont.Height = -11
          TitleFont.Name = 'Tahoma'
          TitleFont.Style = []
          SelectColumnsDialogStrings.Caption = 'Select columns'
          SelectColumnsDialogStrings.OK = '&OK'
          SelectColumnsDialogStrings.NoSelectionWarning = 'At least one column must be visible!'
          EditControls = <>
          RowsHeight = 17
          TitleRowHeight = 17
          Columns = <
            item
              Expanded = False
              FieldName = 'RechungNummer'
              Title.Caption = 'Nummer'
              Width = 100
              Visible = True
            end
            item
              Expanded = False
              FieldName = 'RechDatum'
              Title.Caption = 'Datum'
              Visible = True
            end
            item
              Expanded = False
              FieldName = 'KuNummer'
              Title.Caption = 'Kunde-Nr.'
              Visible = True
            end
            item
              Expanded = False
              FieldName = 'KuName1'
              Title.Caption = 'Kunde'
              Width = 216
              Visible = True
            end>
        end
      end
    end
  end
  object srcKopf: TJvDataSource
    DataSet = LafaktuMemData.memFaktuKopf
    Left = 80
    Top = 120
  end
end
