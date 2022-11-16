object ParameterBrow: TParameterBrow
  Left = 0
  Top = 0
  ActiveControl = edKundeNr
  Caption = 'Parameter --- Kunde'
  ClientHeight = 684
  ClientWidth = 1184
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  KeyPreview = True
  OldCreateOrder = False
  Position = poScreenCenter
  OnClose = FormClose
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object Panel1: TPanel
    AlignWithMargins = True
    Left = 10
    Top = 0
    Width = 1164
    Height = 674
    Margins.Left = 10
    Margins.Top = 0
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object grdPara: TJvDBGrid
      Left = 0
      Top = 66
      Width = 1164
      Height = 583
      Align = alClient
      DataSource = srcPara
      Options = [dgEditing, dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
      TabOrder = 0
      TitleFont.Charset = DEFAULT_CHARSET
      TitleFont.Color = clWindowText
      TitleFont.Height = -11
      TitleFont.Name = 'Tahoma'
      TitleFont.Style = []
      OnDrawColumnCell = grdParaDrawColumnCell
      OnKeyDown = grdParaKeyDown
      OnKeyUp = grdParaKeyUp
      AlternateRowColor = clInactiveBorder
      SelectColumnsDialogStrings.Caption = 'Select columns'
      SelectColumnsDialogStrings.OK = '&OK'
      SelectColumnsDialogStrings.NoSelectionWarning = 'At least one column must be visible!'
      CanDelete = False
      EditControls = <>
      RowsHeight = 17
      TitleRowHeight = 17
      OnCheckIfBooleanField = grdParaCheckIfBooleanField
      Columns = <
        item
          Expanded = False
          FieldName = 'Zeile'
          ReadOnly = True
          Width = 30
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'NurTextID'
          Title.Caption = 'Nur Text-ID'
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'LadisBezeichnung'
          ReadOnly = True
          Title.Caption = 'Ladis-Parameter'
          Width = 200
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'KundeBezeichnung'
          Title.Caption = 'Kunde-Parameter'
          Width = 200
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'MaxWertGruen'
          ReadOnly = True
          Title.Caption = 'bis-gr'#252'n'
          Width = 60
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'MaxWertGelb'
          ReadOnly = True
          Title.Caption = 'bis-gelb'
          Width = 55
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'MaxWertNB'
          ReadOnly = True
          Title.Caption = '0- n. b.'
          Width = 55
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'MaxWertNN'
          ReadOnly = True
          Title.Caption = '0- n. n.'
          Width = 55
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'KundeNummer'
          ReadOnly = True
          Title.Caption = 'Kunde-Nummer'
          Width = 100
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'KundeParaNr'
          Title.Caption = 'Kunde-Para-Nr.'
          Width = 100
          Visible = True
        end>
    end
    object navPara: TJvDBNavigator
      Left = 0
      Top = 649
      Width = 1164
      Height = 25
      DataSource = srcPara
      Align = alBottom
      Kind = dbnHorizontal
      TabOrder = 1
      BeforeAction = navParaBeforeAction
    end
    object Panel2: TPanel
      Left = 0
      Top = 0
      Width = 1164
      Height = 66
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 2
      object lblFirma: TLabel
        Left = 168
        Top = 16
        Width = 3
        Height = 13
      end
      object Label1: TLabel
        Left = 80
        Top = 15
        Width = 30
        Height = 13
        Caption = 'Kunde'
      end
      object Label2: TLabel
        Left = 288
        Top = 45
        Width = 88
        Height = 13
        Caption = 'Suche Kunde-Para'
      end
      object btnKunde: TButton
        Left = 0
        Top = 8
        Width = 75
        Height = 25
        Caption = 'Kunde'
        TabOrder = 0
        OnClick = btnKundeClick
      end
      object edKundeNr: TJvMaskEdit
        Left = 113
        Top = 11
        Width = 48
        Height = 21
        EditMask = '99999;0;_'
        MaxLength = 5
        TabOrder = 1
        OnExit = edKundeNrExit
        OnKeyDown = edKundeNrKeyDown
      end
      object btnTeile: TButton
        Left = 0
        Top = 36
        Width = 129
        Height = 25
        Caption = 'Parameter ausw'#228'hlen'
        TabOrder = 2
        OnClick = btnTeileClick
      end
      object btnSpeichern: TButton
        Left = 135
        Top = 36
        Width = 129
        Height = 25
        Caption = 'In DB eintragen'
        TabOrder = 3
        OnClick = btnSpeichernClick
      end
      object edKundeParaNr: TJvEdit
        Left = 380
        Top = 39
        Width = 121
        Height = 21
        EmptyValue = 'Kunde-Para'
        TabOrder = 4
        OnChange = edKundeParaNrChange
      end
    end
  end
  object srcPara: TDataSource
    Left = 408
    Top = 352
  end
  object srcKunde: TDataSource
    Left = 368
    Top = 296
  end
end
