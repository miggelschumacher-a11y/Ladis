object PreisForm: TPreisForm
  Left = 0
  Top = 0
  Caption = 'Preise'
  ClientHeight = 722
  ClientWidth = 941
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  OnClose = FormClose
  OnResize = FormResize
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object JvPanel1: TJvPanel
    AlignWithMargins = True
    Left = 10
    Top = 0
    Width = 921
    Height = 712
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
      Width = 921
      Height = 69
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 0
      object JvLabel1: TJvLabel
        Left = 8
        Top = 21
        Width = 156
        Height = 23
        Caption = 'Preis-'#196'nderung %'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -19
        Font.Name = 'Tahoma'
        Font.Style = []
        ParentFont = False
        Transparent = True
      end
      object btnPreiseLaden: TJvBitBtn
        Left = 522
        Top = 18
        Width = 132
        Height = 25
        Caption = 'Preise laden'
        TabOrder = 0
        OnClick = btnPreiseLadenClick
      end
      object edFaktor: TJvMaskEdit
        Left = 164
        Top = 15
        Width = 85
        Height = 31
        Alignment = taRightJustify
        EditMask = '#####.##;0;_'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -19
        Font.Name = 'Tahoma'
        Font.Style = []
        MaxLength = 8
        ParentFont = False
        TabOrder = 1
        OnChange = edFaktorChange
      end
      object btnPreiseBerechnen: TJvBitBtn
        Left = 258
        Top = 18
        Width = 132
        Height = 25
        Caption = 'Neue Preise berechnen'
        TabOrder = 2
        OnClick = btnPreiseBerechnenClick
      end
      object btnPreisePreiseUebernehmen: TJvBitBtn
        Left = 390
        Top = 18
        Width = 132
        Height = 25
        Caption = 'Neue Preise '#252'bernehmen'
        Enabled = False
        TabOrder = 3
        OnClick = btnPreisePreiseUebernehmenClick
      end
      object JvBitBtn1: TJvBitBtn
        Left = 654
        Top = 18
        Width = 179
        Height = 25
        Caption = 'Auf gesicherte Preise zur'#252'cksetzen'
        TabOrder = 4
        OnClick = JvBitBtn1Click
      end
      object Button1: TButton
        Left = 833
        Top = 18
        Width = 75
        Height = 25
        Caption = 'Excel-Export'
        TabOrder = 5
        OnClick = Button1Click
      end
    end
    object JvPageControl1: TJvPageControl
      Left = 0
      Top = 69
      Width = 921
      Height = 643
      ActivePage = TabSheet1
      Align = alClient
      OwnerDraw = True
      TabOrder = 1
      OnChange = JvPageControl1Change
      TabPainter = JvTabDefaultPainter1
      object TabSheet1: TTabSheet
        Caption = 'Analysenpreise'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -11
        Font.Name = 'Tahoma'
        Font.Style = []
        ParentFont = False
        object JvPanel3: TJvPanel
          Left = 0
          Top = 0
          Width = 913
          Height = 615
          Align = alClient
          BevelOuter = bvNone
          TabOrder = 0
          object grdAnalysePreis: TDBCtrlGrid
            Left = 0
            Top = 59
            Width = 913
            Height = 531
            Hint = 'Doppelklick '#246'ffnet Analyse'
            Align = alClient
            ColCount = 3
            DataSource = srcAnalysenPreise
            PanelHeight = 132
            PanelWidth = 298
            ParentShowHint = False
            TabOrder = 0
            RowCount = 4
            SelectedColor = clSilver
            ShowHint = True
            OnDblClick = grdAnalysePreisDblClick
            object JvDBHTLabel2: TJvDBHTLabel
              Left = 8
              Top = 6
              Width = 0
              Height = 14
              DataSource = srcAnalysenPreise
            end
            object DBText3: TDBText
              Left = 88
              Top = 6
              Width = 227
              Height = 17
              DataField = 'AnalyseBez'
              DataSource = srcAnalysenPreise
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -11
              Font.Name = 'Tahoma'
              Font.Style = [fsBold]
              ParentFont = False
              OnDblClick = grdAnalysePreisDblClick
            end
            object DBText4: TDBText
              Left = 14
              Top = 6
              Width = 65
              Height = 17
              DataField = 'AnalyseNr'
              DataSource = srcAnalysenPreise
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -11
              Font.Name = 'Tahoma'
              Font.Style = [fsBold]
              ParentFont = False
              OnDblClick = grdAnalysePreisDblClick
            end
            object Label5: TLabel
              Left = 87
              Top = 24
              Width = 68
              Height = 13
              Caption = 'Aktueller Preis'
              OnDblClick = grdAnalysePreisDblClick
            end
            object Label6: TLabel
              Left = 161
              Top = 24
              Width = 55
              Height = 13
              Caption = 'Neuer Preis'
              OnDblClick = grdAnalysePreisDblClick
            end
            object JvDBCheckBox8: TJvDBCheckBox
              Left = 9
              Top = 108
              Width = 97
              Height = 17
              Caption = 'PreisKat4'
              DataField = 'AktivPreisKat4'
              DataSource = srcAnalysenPreise
              TabOrder = 11
              ValueChecked = 'Wahr'
              ValueUnchecked = 'Falsch'
            end
            object JvDBCheckBox4: TJvDBCheckBox
              Left = 9
              Top = 43
              Width = 97
              Height = 17
              Caption = 'VK-Preis'
              DataField = 'AktivVkPreis'
              DataSource = srcAnalysenPreise
              TabOrder = 0
              ValueChecked = 'Wahr'
              ValueUnchecked = 'Falsch'
            end
            object JvDBCheckBox5: TJvDBCheckBox
              Left = 9
              Top = 65
              Width = 97
              Height = 17
              Caption = 'Sonderpreis'
              DataField = 'AktivSonderPreis'
              DataSource = srcAnalysenPreise
              TabOrder = 1
              ValueChecked = 'Wahr'
              ValueUnchecked = 'Falsch'
            end
            object JvDBCheckBox6: TJvDBCheckBox
              Left = 9
              Top = 87
              Width = 97
              Height = 17
              Caption = 'PreisKat2'
              DataField = 'AktivPreisKat2'
              DataSource = srcAnalysenPreise
              TabOrder = 2
              ValueChecked = 'Wahr'
              ValueUnchecked = 'Falsch'
            end
            object DBEdit7: TDBEdit
              Left = 84
              Top = 41
              Width = 73
              Height = 21
              DataField = 'VkPreis'
              DataSource = srcAnalysenPreise
              Enabled = False
              TabOrder = 3
              OnDblClick = grdAnalysePreisDblClick
            end
            object DBEdit8: TDBEdit
              Left = 159
              Top = 41
              Width = 73
              Height = 21
              DataField = 'NeuVkPreis'
              DataSource = srcAnalysenPreise
              TabOrder = 4
              OnDblClick = grdAnalysePreisDblClick
            end
            object DBEdit9: TDBEdit
              Left = 84
              Top = 63
              Width = 73
              Height = 21
              DataField = 'Sonderpreis'
              DataSource = srcAnalysenPreise
              Enabled = False
              TabOrder = 5
              OnDblClick = grdAnalysePreisDblClick
            end
            object DBEdit10: TDBEdit
              Left = 159
              Top = 63
              Width = 73
              Height = 21
              DataField = 'NeuSonderpreis'
              DataSource = srcAnalysenPreise
              TabOrder = 6
              OnDblClick = grdAnalysePreisDblClick
            end
            object DBEdit11: TDBEdit
              Left = 84
              Top = 85
              Width = 73
              Height = 21
              DataField = 'PreisKat2'
              DataSource = srcAnalysenPreise
              Enabled = False
              TabOrder = 7
              OnDblClick = grdAnalysePreisDblClick
            end
            object DBEdit12: TDBEdit
              Left = 159
              Top = 85
              Width = 73
              Height = 21
              DataField = 'NeuPreisKat2'
              DataSource = srcAnalysenPreise
              TabOrder = 8
              OnDblClick = grdAnalysePreisDblClick
            end
            object DBEdit15: TDBEdit
              Left = 84
              Top = 107
              Width = 73
              Height = 21
              DataField = 'PreisKat4'
              DataSource = srcAnalysenPreise
              Enabled = False
              TabOrder = 9
              OnDblClick = grdAnalysePreisDblClick
            end
            object DBEdit16: TDBEdit
              Left = 159
              Top = 107
              Width = 73
              Height = 21
              Hint = 'Ist alter Sonderpreis '
              DataField = 'NeuPreisKat4'
              DataSource = srcAnalysenPreise
              TabOrder = 10
              OnDblClick = grdAnalysePreisDblClick
            end
          end
          object JvPanel6: TJvPanel
            Left = 0
            Top = 0
            Width = 913
            Height = 59
            Align = alTop
            BevelOuter = bvNone
            TabOrder = 1
            object Label8: TLabel
              Left = 14
              Top = 36
              Width = 96
              Height = 13
              Caption = 'Filter Ananlyse-Bez.'
            end
            object Label9: TLabel
              Left = 14
              Top = 13
              Width = 90
              Height = 13
              Caption = 'Filter Ananlyse-Nr.'
            end
            object edAnalysenBez: TJvEdit
              Left = 111
              Top = 32
              Width = 121
              Height = 21
              TabOrder = 0
              OnChange = edAnalysenBezChange
            end
            object btnAlleAnalyseVkPreisAn: TJvBitBtn
              Left = 241
              Top = 3
              Width = 98
              Height = 25
              Caption = 'Alle VK-Preis An'
              TabOrder = 1
              OnClick = btnAlleAnalyseVkPreisAnClick
            end
            object btnAlleAnalyseVkPreisAus: TJvBitBtn
              Left = 241
              Top = 29
              Width = 98
              Height = 25
              Caption = 'Alle VK-Preis Aus'
              TabOrder = 2
              OnClick = btnAlleAnalyseVkPreisAusClick
            end
            object btnAlleAnalyseSonderpreisAn: TJvBitBtn
              Left = 340
              Top = 3
              Width = 106
              Height = 25
              Caption = 'Alle Sonderpreis An'
              TabOrder = 3
              OnClick = btnAlleAnalyseSonderpreisAnClick
            end
            object btnAlleAnalyseSonderpreisAus: TJvBitBtn
              Left = 340
              Top = 29
              Width = 106
              Height = 25
              Caption = 'Alle Sonderpreis Aus'
              TabOrder = 4
              OnClick = btnAlleAnalyseSonderpreisAusClick
            end
            object btnAlleAnalysePreisKat2An: TJvBitBtn
              Left = 447
              Top = 3
              Width = 98
              Height = 25
              Caption = 'Alle PreisKat2 An'
              TabOrder = 5
              OnClick = btnAlleAnalysePreisKat2AnClick
            end
            object btnAlleAnalysePreisKat2Aus: TJvBitBtn
              Left = 447
              Top = 29
              Width = 98
              Height = 25
              Caption = 'Alle PreisKat2 Aus'
              TabOrder = 6
              OnClick = btnAlleAnalysePreisKat2AusClick
            end
            object JvBitBtn2: TJvBitBtn
              Left = 546
              Top = 3
              Width = 98
              Height = 25
              Caption = 'Alle PreisKat4 An'
              TabOrder = 7
              OnClick = JvBitBtn2Click
            end
            object JvBitBtn3: TJvBitBtn
              Left = 546
              Top = 29
              Width = 98
              Height = 25
              Caption = 'Alle PreisKat4 Aus'
              TabOrder = 8
              OnClick = JvBitBtn3Click
            end
            object edAnalysenNr: TJvEdit
              Left = 111
              Top = 9
              Width = 121
              Height = 21
              MaxLength = 8
              TabOrder = 9
              OnChange = edAnalysenBezChange
              NumbersOnly = True
            end
          end
          object JvDBNavigator2: TJvDBNavigator
            Left = 0
            Top = 590
            Width = 913
            Height = 25
            DataSource = srcAnalysenPreise
            VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast]
            Align = alBottom
            Kind = dbnHorizontal
            TabOrder = 2
          end
        end
      end
      object TabSheet2: TTabSheet
        Caption = 'Paketpreise'
        ImageIndex = 1
        object JvPanel4: TJvPanel
          Left = 0
          Top = 0
          Width = 913
          Height = 615
          Align = alClient
          BevelOuter = bvNone
          TabOrder = 0
          object grdPaketPreis: TDBCtrlGrid
            Left = 0
            Top = 59
            Width = 913
            Height = 531
            Hint = 'Doppelklick '#246'ffnet Paket'
            Align = alClient
            ColCount = 3
            DataSource = srcPaketPreis
            PanelHeight = 132
            PanelWidth = 298
            ParentShowHint = False
            TabOrder = 0
            RowCount = 4
            SelectedColor = clSilver
            ShowHint = True
            OnDblClick = grdPaketPreisDblClick
            object JvDBHTLabel1: TJvDBHTLabel
              Left = 8
              Top = 6
              Width = 0
              Height = 14
              DataSource = srcPaketPreis
            end
            object DBText1: TDBText
              Left = 88
              Top = 6
              Width = 227
              Height = 17
              DataField = 'PaketBez'
              DataSource = srcPaketPreis
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -11
              Font.Name = 'Tahoma'
              Font.Style = [fsBold]
              ParentFont = False
              OnDblClick = grdPaketPreisDblClick
            end
            object DBText2: TDBText
              Left = 11
              Top = 6
              Width = 65
              Height = 17
              DataField = 'PaketNr'
              DataSource = srcPaketPreis
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -11
              Font.Name = 'Tahoma'
              Font.Style = [fsBold]
              ParentFont = False
              OnDblClick = grdPaketPreisDblClick
            end
            object Label1: TLabel
              Left = 87
              Top = 24
              Width = 68
              Height = 13
              Caption = 'Aktueller Preis'
              OnDblClick = grdPaketPreisDblClick
            end
            object Label2: TLabel
              Left = 161
              Top = 24
              Width = 55
              Height = 13
              Caption = 'Neuer Preis'
              OnDblClick = grdPaketPreisDblClick
            end
            object JvDBCheckBox7: TJvDBCheckBox
              Left = 9
              Top = 110
              Width = 97
              Height = 17
              Caption = 'PreisKat4'
              DataField = 'AktivPreisKat4'
              DataSource = srcPaketPreis
              TabOrder = 11
              ValueChecked = 'Wahr'
              ValueUnchecked = 'Falsch'
            end
            object JvDBCheckBox1: TJvDBCheckBox
              Left = 9
              Top = 43
              Width = 97
              Height = 17
              Caption = 'VK-Preis'
              DataField = 'AktivVkPreis'
              DataSource = srcPaketPreis
              TabOrder = 0
              ValueChecked = 'Wahr'
              ValueUnchecked = 'Falsch'
            end
            object JvDBCheckBox2: TJvDBCheckBox
              Left = 9
              Top = 65
              Width = 97
              Height = 17
              Caption = 'Sonderpreis'
              DataField = 'AktivSonderPreis'
              DataSource = srcPaketPreis
              TabOrder = 1
              ValueChecked = 'Wahr'
              ValueUnchecked = 'Falsch'
            end
            object JvDBCheckBox3: TJvDBCheckBox
              Left = 9
              Top = 87
              Width = 97
              Height = 17
              Caption = 'PreisKat2'
              DataField = 'AktivPreisKat2'
              DataSource = srcPaketPreis
              TabOrder = 2
              ValueChecked = 'Wahr'
              ValueUnchecked = 'Falsch'
            end
            object DBEdit1: TDBEdit
              Left = 84
              Top = 41
              Width = 73
              Height = 21
              DataField = 'VkPreis'
              DataSource = srcPaketPreis
              Enabled = False
              TabOrder = 3
              OnDblClick = grdPaketPreisDblClick
            end
            object DBEdit2: TDBEdit
              Left = 159
              Top = 41
              Width = 73
              Height = 21
              DataField = 'NeuVkPreis'
              DataSource = srcPaketPreis
              TabOrder = 4
              OnDblClick = grdPaketPreisDblClick
            end
            object DBEdit3: TDBEdit
              Left = 84
              Top = 63
              Width = 73
              Height = 21
              DataField = 'Sonderpreis'
              DataSource = srcPaketPreis
              Enabled = False
              TabOrder = 5
              OnDblClick = grdPaketPreisDblClick
            end
            object DBEdit4: TDBEdit
              Left = 159
              Top = 63
              Width = 73
              Height = 21
              DataField = 'NeuSonderpreis'
              DataSource = srcPaketPreis
              TabOrder = 6
              OnDblClick = grdPaketPreisDblClick
            end
            object DBEdit5: TDBEdit
              Left = 84
              Top = 85
              Width = 73
              Height = 21
              DataField = 'PreisKat2'
              DataSource = srcPaketPreis
              Enabled = False
              TabOrder = 7
              OnDblClick = grdPaketPreisDblClick
            end
            object DBEdit6: TDBEdit
              Left = 159
              Top = 85
              Width = 73
              Height = 21
              DataField = 'NeuPreisKat2'
              DataSource = srcPaketPreis
              TabOrder = 8
              OnDblClick = grdPaketPreisDblClick
            end
            object DBEdit17: TDBEdit
              Left = 84
              Top = 107
              Width = 73
              Height = 21
              DataField = 'PreisKat4'
              DataSource = srcPaketPreis
              Enabled = False
              TabOrder = 9
              OnDblClick = grdPaketPreisDblClick
            end
            object DBEdit18: TDBEdit
              Left = 159
              Top = 107
              Width = 73
              Height = 21
              Hint = 'Ist alter Sonderpreis '
              DataField = 'NeuPreisKat4'
              DataSource = srcPaketPreis
              TabOrder = 10
              OnDblClick = grdPaketPreisDblClick
            end
          end
          object JvPanel5: TJvPanel
            Left = 0
            Top = 0
            Width = 913
            Height = 59
            Align = alTop
            BevelOuter = bvNone
            TabOrder = 1
            object Label4: TLabel
              Left = 14
              Top = 35
              Width = 79
              Height = 13
              Caption = 'Filter Paket-Bez.'
            end
            object edPaketBez: TJvEdit
              Left = 99
              Top = 31
              Width = 121
              Height = 21
              TabOrder = 0
              OnChange = edPaketBezChange
            end
            object btnAllePaketVkPreisAn: TJvBitBtn
              Left = 226
              Top = 3
              Width = 98
              Height = 25
              Caption = 'Alle VK-Preis An'
              TabOrder = 1
              OnClick = btnAllePaketVkPreisAnClick
            end
            object btnAlleVkPreisAus: TJvBitBtn
              Left = 226
              Top = 29
              Width = 98
              Height = 25
              Caption = 'Alle VK-Preis Aus'
              TabOrder = 2
              OnClick = btnAlleVkPreisAusClick
            end
            object btnAllePaketSonderpreisAn: TJvBitBtn
              Left = 325
              Top = 3
              Width = 106
              Height = 25
              Caption = 'Alle Sonderpreis An'
              TabOrder = 3
              OnClick = btnAllePaketSonderpreisAnClick
            end
            object btnAlleSonderpreisAus: TJvBitBtn
              Left = 325
              Top = 29
              Width = 106
              Height = 25
              Caption = 'Alle Sonderpreis Aus'
              TabOrder = 4
              OnClick = btnAlleSonderpreisAusClick
            end
            object btnAllePaketPreisKat2An: TJvBitBtn
              Left = 432
              Top = 3
              Width = 98
              Height = 25
              Caption = 'Alle PreisKat2 An'
              TabOrder = 5
              OnClick = btnAllePaketPreisKat2AnClick
            end
            object btnAllePreisKat2Aus: TJvBitBtn
              Left = 432
              Top = 29
              Width = 98
              Height = 25
              Caption = 'Alle PreisKat2 Aus'
              TabOrder = 6
              OnClick = btnAllePreisKat2AusClick
            end
            object JvBitBtn4: TJvBitBtn
              Left = 531
              Top = 3
              Width = 98
              Height = 25
              Caption = 'Alle PreisKat4 An'
              TabOrder = 7
              OnClick = JvBitBtn4Click
            end
            object JvBitBtn5: TJvBitBtn
              Left = 531
              Top = 29
              Width = 98
              Height = 25
              Caption = 'Alle PreisKat4 Aus'
              TabOrder = 8
              OnClick = JvBitBtn5Click
            end
          end
          object JvDBNavigator1: TJvDBNavigator
            Left = 0
            Top = 590
            Width = 913
            Height = 25
            DataSource = srcPaketPreis
            VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast]
            Align = alBottom
            Kind = dbnHorizontal
            TabOrder = 2
          end
        end
      end
      object TabSheet3: TTabSheet
        Caption = 'Fix-Para-Preise'
        ImageIndex = 2
        object JvPanel7: TJvPanel
          Left = 0
          Top = 0
          Width = 913
          Height = 615
          Align = alClient
          BevelOuter = bvNone
          TabOrder = 0
          object JvPanel8: TJvPanel
            Left = 0
            Top = 0
            Width = 913
            Height = 59
            Align = alTop
            BevelOuter = bvNone
            TabOrder = 0
            object Label3: TLabel
              Left = 14
              Top = 11
              Width = 62
              Height = 13
              Caption = 'Filter Gruppe'
            end
            object Label7: TLabel
              Left = 14
              Top = 35
              Width = 87
              Height = 13
              Caption = 'Filter Bezeichnung'
            end
            object edFixParaGruppe: TJvEdit
              Left = 105
              Top = 5
              Width = 121
              Height = 21
              TabOrder = 0
              OnChange = edFixParaBezChange
            end
            object btnFixParaPreisAllAn: TJvBitBtn
              Left = 232
              Top = 2
              Width = 98
              Height = 25
              Caption = 'Alle VK-Preis An'
              TabOrder = 2
              OnClick = btnFixParaPreisAllAnClick
            end
            object btnFixParaPreisAllAus: TJvBitBtn
              Left = 232
              Top = 28
              Width = 98
              Height = 25
              Caption = 'Alle VK-Preis Aus'
              TabOrder = 3
              OnClick = btnFixParaPreisAllAusClick
            end
            object edFixParaBez: TJvEdit
              Left = 105
              Top = 29
              Width = 121
              Height = 21
              TabOrder = 1
              OnChange = edFixParaBezChange
            end
            object JvBitBtn6: TJvBitBtn
              Left = 332
              Top = 2
              Width = 98
              Height = 25
              Caption = 'Alle VK-Preis 2 An'
              TabOrder = 4
              OnClick = JvBitBtn6Click
            end
            object JvBitBtn7: TJvBitBtn
              Left = 332
              Top = 28
              Width = 98
              Height = 25
              Caption = 'Alle VK-Preis 2 Aus'
              TabOrder = 5
              OnClick = JvBitBtn7Click
            end
          end
          object JvPanel9: TJvPanel
            Left = 0
            Top = 59
            Width = 913
            Height = 556
            Align = alClient
            BevelOuter = bvNone
            TabOrder = 1
            object grdFixParaPreise: TDBCtrlGrid
              Left = 0
              Top = 0
              Width = 911
              Height = 528
              Hint = 'Doppelklick '#246'ffnet Fix-Parameter'
              Align = alClient
              ColCount = 3
              DataSource = srcFixParaPreise
              PanelHeight = 132
              PanelWidth = 298
              ParentShowHint = False
              TabOrder = 0
              TabStop = False
              RowCount = 4
              SelectedColor = clSilver
              ShowHint = True
              OnDblClick = grdFixParaPreiseDblClick
              ExplicitWidth = 913
              ExplicitHeight = 531
              object DBText5: TDBText
                Left = 5
                Top = 6
                Width = 270
                Height = 17
                DataField = 'ParaFixGruppe'
                DataSource = srcFixParaPreise
                Font.Charset = DEFAULT_CHARSET
                Font.Color = clWindowText
                Font.Height = -11
                Font.Name = 'Tahoma'
                Font.Style = [fsBold]
                ParentFont = False
                OnDblClick = grdFixParaPreiseDblClick
              end
              object DBText6: TDBText
                Left = 5
                Top = 23
                Width = 272
                Height = 17
                DataField = 'ParaFixBez'
                DataSource = srcFixParaPreise
                Font.Charset = DEFAULT_CHARSET
                Font.Color = clWindowText
                Font.Height = -11
                Font.Name = 'Tahoma'
                Font.Style = [fsBold]
                ParentFont = False
                OnDblClick = grdFixParaPreiseDblClick
              end
              object DBCheckBox2: TDBCheckBox
                Left = 11
                Top = 61
                Width = 97
                Height = 17
                Caption = 'VK-Preis 2'
                DataField = 'AktivVkPreis2'
                DataSource = srcFixParaPreise
                TabOrder = 5
                ValueChecked = 'Wahr'
                ValueUnchecked = 'Falsch'
              end
              object DBCheckBox1: TDBCheckBox
                Left = 11
                Top = 41
                Width = 97
                Height = 17
                Caption = 'VK-Preis'
                DataField = 'AktivVkPreis'
                DataSource = srcFixParaPreise
                TabOrder = 0
                ValueChecked = 'Wahr'
                ValueUnchecked = 'Falsch'
              end
              object DBEdit13: TDBEdit
                Left = 77
                Top = 38
                Width = 73
                Height = 21
                DataField = 'VkPreis'
                DataSource = srcFixParaPreise
                Enabled = False
                TabOrder = 1
                OnDblClick = grdFixParaPreiseDblClick
              end
              object DBEdit14: TDBEdit
                Left = 151
                Top = 38
                Width = 73
                Height = 21
                DataField = 'NeuVkPreis'
                DataSource = srcFixParaPreise
                TabOrder = 2
                OnDblClick = grdFixParaPreiseDblClick
              end
              object DBEdit19: TDBEdit
                Left = 77
                Top = 60
                Width = 73
                Height = 21
                DataField = 'VkPreis2'
                DataSource = srcFixParaPreise
                Enabled = False
                TabOrder = 3
                OnDblClick = grdFixParaPreiseDblClick
              end
              object DBEdit20: TDBEdit
                Left = 151
                Top = 60
                Width = 73
                Height = 21
                Hint = 'Ist alter VK-Preis'
                DataField = 'NeuVkPreis2'
                DataSource = srcFixParaPreise
                TabOrder = 4
                OnDblClick = grdFixParaPreiseDblClick
              end
            end
            object JvDBNavigator3: TJvDBNavigator
              Left = 0
              Top = 531
              Width = 913
              Height = 25
              DataSource = srcFixParaPreise
              VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast]
              Align = alBottom
              Kind = dbnHorizontal
              TabOrder = 1
            end
          end
        end
      end
    end
  end
  object srcAnalysenPreise: TDataSource
    Left = 232
    Top = 336
  end
  object srcPaketPreis: TDataSource
    Left = 328
    Top = 344
  end
  object JvTabDefaultPainter1: TJvTabDefaultPainter
    ActiveFont.Charset = DEFAULT_CHARSET
    ActiveFont.Color = clHighlight
    ActiveFont.Height = -11
    ActiveFont.Name = 'Tahoma'
    ActiveFont.Style = []
    InactiveFont.Charset = DEFAULT_CHARSET
    InactiveFont.Color = clWindowText
    InactiveFont.Height = -11
    InactiveFont.Name = 'Tahoma'
    InactiveFont.Style = []
    DisabledFont.Charset = DEFAULT_CHARSET
    DisabledFont.Color = clGrayText
    DisabledFont.Height = -11
    DisabledFont.Name = 'Tahoma'
    DisabledFont.Style = []
    Left = 368
    Top = 512
  end
  object srcFixParaPreise: TDataSource
    Left = 544
    Top = 344
  end
  object OpenTextFileDialog1: TOpenTextFileDialog
    Filter = 'CSV (Excel)|*.csv'
    Options = [ofOverwritePrompt, ofHideReadOnly, ofEnableSizing]
    Left = 736
    Top = 184
  end
  object JvOpenDialog1: TJvOpenDialog
    Height = 0
    Width = 0
    Left = 704
    Top = 288
  end
end
