object WirkstoffForm: TWirkstoffForm
  Left = 0
  Top = 0
  Caption = 'Wirkstoff-Listen'
  ClientHeight = 638
  ClientWidth = 606
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  OnClose = FormClose
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object JvPanel1: TJvPanel
    AlignWithMargins = True
    Left = 10
    Top = 0
    Width = 586
    Height = 628
    Margins.Left = 10
    Margins.Top = 0
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object grdDoc: TJvDBGrid
      Left = 0
      Top = 41
      Width = 586
      Height = 562
      Align = alClient
      BorderStyle = bsNone
      DataSource = srcDoc
      TabOrder = 0
      TitleFont.Charset = DEFAULT_CHARSET
      TitleFont.Color = clWindowText
      TitleFont.Height = -11
      TitleFont.Name = 'Tahoma'
      TitleFont.Style = []
      OnDrawColumnCell = grdDocDrawColumnCell
      OnEditButtonClick = grdDocEditButtonClick
      BevelInner = bvNone
      BevelOuter = bvNone
      SortedField = 'Name'
      SelectColumnsDialogStrings.Caption = 'Select columns'
      SelectColumnsDialogStrings.OK = '&OK'
      SelectColumnsDialogStrings.NoSelectionWarning = 'At least one column must be visible!'
      EditControls = <>
      RowsHeight = 17
      TitleRowHeight = 17
      OnCheckIfBooleanField = grdDocCheckIfBooleanField
      Columns = <
        item
          Expanded = False
          FieldName = 'ID'
          PopupMenu = JvPopupMenu1
          ReadOnly = True
          Title.Caption = 'DB-ID'
          Width = 45
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'Name'
          PopupMenu = JvPopupMenu1
          Width = 125
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'AngelegtAm'
          PopupMenu = JvPopupMenu1
          ReadOnly = True
          Title.Caption = 'Angelegt am'
          Width = 125
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'AngelegtVon'
          PopupMenu = JvPopupMenu1
          ReadOnly = True
          Title.Caption = 'Angelegt von'
          Width = 125
          Visible = True
        end
        item
          ButtonStyle = cbsEllipsis
          Expanded = False
          FieldName = 'GueltigAb'
          PopupMenu = JvPopupMenu1
          Title.Caption = 'G'#252'ltig ab'
          Visible = False
        end
        item
          Expanded = False
          FieldName = 'Aktiv'
          PopupMenu = JvPopupMenu1
          Width = 30
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'DocumentVorhanden'
          PopupMenu = JvPopupMenu1
          ReadOnly = True
          Title.Caption = 'Dokument'
          Width = 85
          Visible = True
        end>
    end
    object JvPanel2: TJvPanel
      Left = 0
      Top = 0
      Width = 586
      Height = 41
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 1
      object Label1: TLabel
        Left = 0
        Top = 14
        Width = 64
        Height = 13
        Caption = 'Namen filtern'
      end
      object Label2: TLabel
        Left = 208
        Top = 14
        Width = 90
        Height = 13
        Caption = 'Aktiv-Status filtern'
      end
      object edName: TJvEdit
        Left = 66
        Top = 10
        Width = 121
        Height = 21
        EmptyValue = 'Name'
        TabOrder = 0
        OnChange = edNameChange
      end
      object cmbAktiv: TJvComboBox
        Left = 304
        Top = 10
        Width = 113
        Height = 21
        Style = csDropDownList
        TabOrder = 1
        Text = 'Nur Aktive'
        OnChange = cmbAktivChange
        Items.Strings = (
          'Alle'
          'Nur Aktive'
          'Nur Deaktive')
        ItemIndex = 1
      end
      object btnAuswahl: TJvBitBtn
        Left = 419
        Top = 9
        Width = 86
        Height = 23
        Caption = 'Ausw'#228'hlen'
        Kind = bkOK
        NumGlyphs = 2
        TabOrder = 2
      end
    end
    object JvDBNavigator1: TJvDBNavigator
      Left = 0
      Top = 603
      Width = 586
      Height = 25
      DataSource = srcDoc
      Align = alBottom
      Kind = dbnHorizontal
      TabOrder = 2
      BeforeAction = JvDBNavigator1BeforeAction
      ExplicitTop = 626
      ExplicitWidth = 943
    end
  end
  object srcDoc: TJvDataSource
    OnDataSetScrolled = srcDocDataSetScrolled
    Left = 384
    Top = 280
  end
  object JvPopupMenu1: TJvPopupMenu
    ImageMargin.Left = 0
    ImageMargin.Top = 0
    ImageMargin.Right = 0
    ImageMargin.Bottom = 0
    ImageSize.Height = 0
    ImageSize.Width = 0
    Left = 264
    Top = 272
    object mnZuweisen: TMenuItem
      Caption = 'Dokument zuweisen'
      OnClick = mnZuweisenClick
    end
    object mnEntfernen: TMenuItem
      Caption = 'Dokument entfernen'
      OnClick = mnEntfernenClick
    end
    object mnAnsehen: TMenuItem
      Caption = 'Dokument ansehen'
      OnClick = mnAnsehenClick
    end
    object InDateispeichern1: TMenuItem
      Caption = 'Dokument in Datei speichern'
      OnClick = InDateispeichern1Click
    end
  end
  object JvOpenDialog1: TJvOpenDialog
    Filter = 'PDF|*.PDF'
    Height = 0
    Width = 0
    Left = 352
    Top = 176
  end
end
