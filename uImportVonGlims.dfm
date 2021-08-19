object ImportVonGlims: TImportVonGlims
  Left = 0
  Top = 0
  Caption = 'Import aus Global-LIMS'
  ClientHeight = 620
  ClientWidth = 767
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  OnClose = FormClose
  PixelsPerInch = 96
  TextHeight = 13
  object Panel1: TPanel
    AlignWithMargins = True
    Left = 10
    Top = 10
    Width = 747
    Height = 600
    Margins.Left = 10
    Margins.Top = 10
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object Panel3: TPanel
      Left = 0
      Top = 50
      Width = 747
      Height = 519
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 0
      object mmInfo: TJvMemo
        AlignWithMargins = True
        Left = 0
        Top = 3
        Width = 747
        Height = 513
        Margins.Left = 0
        Margins.Right = 0
        Align = alClient
        Color = clInfoBk
        ReadOnly = True
        ScrollBars = ssBoth
        TabOrder = 0
      end
    end
    object Panel4: TPanel
      Left = 0
      Top = 0
      Width = 747
      Height = 50
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 1
      object grpMesswerte: TJvGroupBox
        AlignWithMargins = True
        Left = 586
        Top = 0
        Width = 104
        Height = 50
        Margins.Top = 0
        Margins.Right = 0
        Margins.Bottom = 0
        Align = alLeft
        Caption = 'Messwerte'
        TabOrder = 0
        Checkable = True
        PropagateEnable = True
        object chbMesswerteUeberschreiben: TCheckBox
          Left = 16
          Top = 21
          Width = 97
          Height = 17
          Caption = #220'berschreiben'
          Checked = True
          Enabled = False
          State = cbChecked
          TabOrder = 1
        end
      end
      object grpKunden: TJvGroupBox
        Left = 0
        Top = 0
        Width = 105
        Height = 50
        Align = alLeft
        Caption = 'Kunden'
        TabOrder = 1
        Checkable = True
        PropagateEnable = True
        object chbKundenUeberschreiben: TCheckBox
          Left = 16
          Top = 21
          Width = 97
          Height = 17
          Caption = #220'berschreiben'
          TabOrder = 1
        end
      end
      object grpProben: TJvGroupBox
        AlignWithMargins = True
        Left = 224
        Top = 0
        Width = 113
        Height = 50
        Margins.Top = 0
        Margins.Right = 0
        Margins.Bottom = 0
        Align = alLeft
        Caption = 'Proben'
        TabOrder = 2
        Checkable = True
        PropagateEnable = True
        object chbProbenUeberschreiben: TCheckBox
          Left = 16
          Top = 21
          Width = 97
          Height = 17
          Caption = #220'berschreiben'
          TabOrder = 1
        end
      end
      object grpAnsprechpartner: TJvGroupBox
        AlignWithMargins = True
        Left = 108
        Top = 0
        Width = 113
        Height = 50
        Margins.Top = 0
        Margins.Right = 0
        Margins.Bottom = 0
        Align = alLeft
        Caption = 'Ansprechpartner'
        TabOrder = 3
        Checkable = True
        PropagateEnable = True
        object chbAnsprechpartnerUeberschreiben: TCheckBox
          Left = 16
          Top = 21
          Width = 97
          Height = 17
          Caption = #220'berschreiben'
          TabOrder = 1
        end
      end
      object grpProbePruefauftrag: TJvGroupBox
        AlignWithMargins = True
        Left = 463
        Top = 0
        Width = 120
        Height = 50
        Margins.Top = 0
        Margins.Right = 0
        Margins.Bottom = 0
        Align = alLeft
        Caption = 'Probe-Pr'#252'fauftrag'
        TabOrder = 4
        Checkable = True
        PropagateEnable = True
        object chbProbePruefauftragUeberschreiben: TCheckBox
          Left = 16
          Top = 21
          Width = 97
          Height = 17
          Caption = #220'berschreiben'
          Checked = True
          Enabled = False
          State = cbChecked
          TabOrder = 1
        end
      end
      object grpPruef: TJvGroupBox
        AlignWithMargins = True
        Left = 340
        Top = 0
        Width = 120
        Height = 50
        Margins.Top = 0
        Margins.Right = 0
        Margins.Bottom = 0
        Align = alLeft
        Caption = 'Pr'#252'f'
        TabOrder = 5
        Checkable = True
        PropagateEnable = True
        object chbPruefUeberschreiben: TCheckBox
          Left = 16
          Top = 21
          Width = 97
          Height = 17
          Caption = #220'berschreiben'
          TabOrder = 1
        end
      end
    end
    object Panel2: TPanel
      Left = 0
      Top = 569
      Width = 747
      Height = 31
      Align = alBottom
      BevelOuter = bvNone
      TabOrder = 2
      object Button1: TButton
        Left = -1
        Top = 6
        Width = 80
        Height = 25
        Caption = 'Import starten'
        TabOrder = 0
        OnClick = Button1Click
      end
      object Button2: TButton
        Left = 80
        Top = 6
        Width = 141
        Height = 25
        Caption = 'Import protokoll speichern'
        TabOrder = 1
        OnClick = Button2Click
      end
    end
  end
  object SaveTextFileDialog1: TSaveTextFileDialog
    DefaultExt = 'prot'
    Filter = 'prot|*.prot'
    Left = 368
    Top = 344
  end
end
