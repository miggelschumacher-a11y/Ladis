object LafaktuBelegForm: TLafaktuBelegForm
  Left = 0
  Top = 0
  Caption = 'Rechnungen und Gutschriften'
  ClientHeight = 640
  ClientWidth = 939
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
    Width = 919
    Height = 630
    Margins.Left = 10
    Margins.Top = 0
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object JvPanel2: TJvPanel
      Left = 0
      Top = 0
      Width = 919
      Height = 57
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 0
      object lbBelegNr: TLabel
        Left = 9
        Top = 27
        Width = 45
        Height = 13
        Caption = 'Beleg-Nr.'
      end
      object Label1: TLabel
        Left = 127
        Top = 27
        Width = 21
        Height = 13
        Caption = 'Jahr'
      end
      object edBelegNr: TJvEdit
        Left = 56
        Top = 23
        Width = 65
        Height = 21
        MaxLength = 6
        TabOrder = 0
        NumbersOnly = True
      end
      object cmbJahr: TJvComboBox
        Left = 152
        Top = 23
        Width = 74
        Height = 21
        Style = csDropDownList
        TabOrder = 1
      end
      object btnLadeBelegNr: TJvBitBtn
        Left = 232
        Top = 20
        Width = 97
        Height = 25
        Caption = 'Lade &Beleg-Nr.'
        TabOrder = 2
        OnClick = btnLadeBelegNrClick
      end
    end
    object JvPanel4: TJvPanel
      Left = 0
      Top = 57
      Width = 919
      Height = 573
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 1
      object tabBeleg: TJvTabControl
        Left = 0
        Top = 0
        Width = 721
        Height = 573
        Align = alLeft
        TabOrder = 0
        Tabs.Strings = (
          'Rechnungen'
          'Gutschriften')
        TabIndex = 0
        object grdKopf: TJvDBUltimGrid
          AlignWithMargins = True
          Left = 7
          Top = 27
          Width = 707
          Height = 539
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
          SortWith = swFields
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
      object JvPanel3: TJvPanel
        Left = 721
        Top = 0
        Width = 198
        Height = 573
        Align = alClient
        BevelOuter = bvNone
        TabOrder = 1
        ExplicitLeft = 537
        ExplicitWidth = 382
        object JvEmbeddedFormPanel1: TJvEmbeddedFormPanel
          Left = 0
          Top = 0
          Width = 198
          Height = 321
          AlwaysVisible = False
          Align = alTop
          TabOrder = 0
          ExplicitWidth = 382
        end
      end
    end
  end
  object srcKopf: TJvDataSource
    DataSet = LafaktuMemData.mtFakturKopf
    Left = 80
    Top = 120
  end
  object ActionList1: TActionList
    Left = 408
    Top = 32
    object Action1: TAction
      Caption = 'Action1'
      ShortCut = 16450
    end
  end
end
