object UniLabForm: TUniLabForm
  Left = 0
  Top = 0
  BorderWidth = 10
  Caption = 'UniLab'
  ClientHeight = 875
  ClientWidth = 813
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
  PixelsPerInch = 96
  TextHeight = 13
  object Panel1: TPanel
    Left = 0
    Top = 0
    Width = 813
    Height = 875
    Margins.Left = 0
    Margins.Top = 5
    Margins.Right = 0
    Margins.Bottom = 0
    Align = alClient
    BevelOuter = bvNone
    DragCursor = crHandPoint
    TabOrder = 0
    object PageControl1: TPageControl
      Left = 0
      Top = 0
      Width = 813
      Height = 875
      ActivePage = TabSheet2
      Align = alClient
      TabOrder = 0
      object TabSheet1: TTabSheet
        AlignWithMargins = True
        Margins.Left = 5
        Margins.Top = 5
        Margins.Right = 5
        Margins.Bottom = 5
        Caption = 'Properties'
        ExplicitLeft = 0
        ExplicitTop = 0
        ExplicitWidth = 0
        ExplicitHeight = 0
        object DBGrid1: TDBGrid
          Left = 0
          Top = 0
          Width = 795
          Height = 837
          Align = alClient
          DataSource = srcProp
          TabOrder = 0
          TitleFont.Charset = DEFAULT_CHARSET
          TitleFont.Color = clWindowText
          TitleFont.Height = -11
          TitleFont.Name = 'Tahoma'
          TitleFont.Style = []
        end
        object Button1: TButton
          Left = 16
          Top = 536
          Width = 107
          Height = 25
          Caption = 'Save Properties'
          TabOrder = 1
          OnClick = Button1Click
        end
      end
      object TabSheet2: TTabSheet
        Caption = 'TabSheet2'
        ImageIndex = 1
        object Label1: TLabel
          Left = 0
          Top = 0
          Width = 805
          Height = 13
          Align = alTop
          Caption = 'SC'
          ExplicitWidth = 13
        end
        object Label2: TLabel
          Left = 0
          Top = 76
          Width = 805
          Height = 13
          Align = alTop
          Caption = 'Label2'
          ExplicitWidth = 31
        end
        object DBGrid2: TDBGrid
          AlignWithMargins = True
          Left = 3
          Top = 16
          Width = 799
          Height = 57
          Align = alTop
          DataSource = srcSC
          TabOrder = 0
          TitleFont.Charset = DEFAULT_CHARSET
          TitleFont.Color = clWindowText
          TitleFont.Height = -11
          TitleFont.Name = 'Tahoma'
          TitleFont.Style = []
        end
        object Panel2: TPanel
          Left = 0
          Top = 89
          Width = 805
          Height = 758
          Margins.Left = 0
          Margins.Top = 5
          Margins.Right = 0
          Margins.Bottom = 0
          Align = alClient
          BevelOuter = bvNone
          DragCursor = crHandPoint
          TabOrder = 1
          object PageControl2: TPageControl
            Left = 0
            Top = 0
            Width = 805
            Height = 758
            ActivePage = TabSheet4
            Align = alClient
            TabOrder = 0
            object TabSheet3: TTabSheet
              AlignWithMargins = True
              Margins.Left = 5
              Margins.Top = 5
              Margins.Right = 5
              Margins.Bottom = 5
              Caption = 'Properties'
              ExplicitLeft = 0
              ExplicitTop = 0
              ExplicitWidth = 0
              ExplicitHeight = 0
              object DBGrid3: TDBGrid
                Left = 0
                Top = 0
                Width = 787
                Height = 720
                Align = alClient
                DataSource = srcProp
                TabOrder = 0
                TitleFont.Charset = DEFAULT_CHARSET
                TitleFont.Color = clWindowText
                TitleFont.Height = -11
                TitleFont.Name = 'Tahoma'
                TitleFont.Style = []
              end
              object Button2: TButton
                Left = 16
                Top = 536
                Width = 107
                Height = 25
                Caption = 'Save Properties'
                TabOrder = 1
                OnClick = Button1Click
              end
            end
            object TabSheet4: TTabSheet
              Caption = 'TabSheet2'
              ImageIndex = 1
              object Label3: TLabel
                Left = 0
                Top = 0
                Width = 797
                Height = 13
                Align = alTop
                Caption = 'SC'
                ExplicitWidth = 13
              end
              object Label4: TLabel
                Left = 0
                Top = 76
                Width = 797
                Height = 13
                Align = alTop
                Caption = 'Label2'
                ExplicitWidth = 31
              end
              object DBGrid4: TDBGrid
                AlignWithMargins = True
                Left = 3
                Top = 16
                Width = 791
                Height = 57
                Align = alTop
                DataSource = srcSC
                TabOrder = 0
                TitleFont.Charset = DEFAULT_CHARSET
                TitleFont.Color = clWindowText
                TitleFont.Height = -11
                TitleFont.Name = 'Tahoma'
                TitleFont.Style = []
              end
              object Panel3: TPanel
                Left = 0
                Top = 89
                Width = 797
                Height = 641
                Margins.Left = 0
                Margins.Top = 5
                Margins.Right = 0
                Margins.Bottom = 0
                Align = alClient
                BevelOuter = bvNone
                DragCursor = crHandPoint
                TabOrder = 1
                object PageControl3: TPageControl
                  Left = 0
                  Top = 0
                  Width = 797
                  Height = 641
                  ActivePage = TabSheet6
                  Align = alClient
                  TabOrder = 0
                  object TabSheet5: TTabSheet
                    AlignWithMargins = True
                    Margins.Left = 5
                    Margins.Top = 5
                    Margins.Right = 5
                    Margins.Bottom = 5
                    Caption = 'Properties'
                    ExplicitLeft = 0
                    ExplicitTop = 0
                    ExplicitWidth = 0
                    ExplicitHeight = 0
                    object DBGrid5: TDBGrid
                      Left = 0
                      Top = 0
                      Width = 779
                      Height = 603
                      Align = alClient
                      DataSource = srcProp
                      TabOrder = 0
                      TitleFont.Charset = DEFAULT_CHARSET
                      TitleFont.Color = clWindowText
                      TitleFont.Height = -11
                      TitleFont.Name = 'Tahoma'
                      TitleFont.Style = []
                    end
                    object Button3: TButton
                      Left = 16
                      Top = 536
                      Width = 107
                      Height = 25
                      Caption = 'Save Properties'
                      TabOrder = 1
                      OnClick = Button1Click
                    end
                  end
                  object TabSheet6: TTabSheet
                    Caption = 'TabSheet2'
                    ImageIndex = 1
                    object Label5: TLabel
                      Left = 0
                      Top = 0
                      Width = 789
                      Height = 13
                      Align = alTop
                      Caption = 'SC'
                      ExplicitWidth = 13
                    end
                    object Label6: TLabel
                      Left = 0
                      Top = 76
                      Width = 789
                      Height = 13
                      Align = alTop
                      Caption = 'Label2'
                      ExplicitWidth = 31
                    end
                    object DBGrid6: TDBGrid
                      AlignWithMargins = True
                      Left = 3
                      Top = 16
                      Width = 783
                      Height = 57
                      Align = alTop
                      DataSource = srcSC
                      TabOrder = 0
                      TitleFont.Charset = DEFAULT_CHARSET
                      TitleFont.Color = clWindowText
                      TitleFont.Height = -11
                      TitleFont.Name = 'Tahoma'
                      TitleFont.Style = []
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end
  object Panel4: TPanel
    Left = 0
    Top = 0
    Width = 813
    Height = 875
    Margins.Left = 0
    Margins.Top = 5
    Margins.Right = 0
    Margins.Bottom = 0
    Align = alClient
    BevelOuter = bvNone
    DragCursor = crHandPoint
    TabOrder = 1
    object PageControl4: TPageControl
      Left = 0
      Top = 0
      Width = 813
      Height = 875
      ActivePage = TabSheet9
      Align = alClient
      TabOrder = 0
      object TabSheet7: TTabSheet
        AlignWithMargins = True
        Margins.Left = 5
        Margins.Top = 5
        Margins.Right = 5
        Margins.Bottom = 5
        Caption = 'Properties'
        ExplicitLeft = 0
        ExplicitTop = 0
        ExplicitWidth = 0
        ExplicitHeight = 0
        object DBGrid7: TDBGrid
          Left = 0
          Top = 0
          Width = 795
          Height = 837
          Align = alClient
          DataSource = srcProp
          TabOrder = 0
          TitleFont.Charset = DEFAULT_CHARSET
          TitleFont.Color = clWindowText
          TitleFont.Height = -11
          TitleFont.Name = 'Tahoma'
          TitleFont.Style = []
        end
        object Button4: TButton
          Left = 16
          Top = 536
          Width = 107
          Height = 25
          Caption = 'Save Properties'
          TabOrder = 1
          OnClick = Button1Click
        end
      end
      object TabSheet8: TTabSheet
        AlignWithMargins = True
        Margins.Left = 5
        Margins.Top = 5
        Margins.Right = 5
        Margins.Bottom = 5
        Caption = 'ROOT'
        ImageIndex = 1
        ExplicitLeft = 0
        ExplicitTop = 0
        ExplicitWidth = 0
        ExplicitHeight = 0
        object Label12: TLabel
          Left = 0
          Top = 0
          Width = 29
          Height = 13
          Align = alTop
          Caption = 'ROOT'
        end
        object Label13: TLabel
          Left = 0
          Top = 70
          Width = 13
          Height = 13
          Align = alTop
          Caption = 'GK'
        end
        object Label7: TLabel
          Left = 0
          Top = 225
          Width = 9
          Height = 13
          Align = alTop
          Caption = 'IL'
        end
        object Label8: TLabel
          Left = 0
          Top = 380
          Width = 13
          Height = 13
          Align = alTop
          Caption = 'PG'
        end
        object Label10: TLabel
          Left = 0
          Top = 535
          Width = 44
          Height = 13
          Align = alTop
          Caption = 'PG -> PA'
        end
        object Label9: TLabel
          Left = 0
          Top = 690
          Width = 44
          Height = 13
          Align = alTop
          Caption = 'PA -> GK'
        end
        object DBGrid14: TDBGrid
          Left = 0
          Top = 13
          Width = 795
          Height = 57
          Align = alTop
          DataSource = srcSC
          TabOrder = 0
          TitleFont.Charset = DEFAULT_CHARSET
          TitleFont.Color = clWindowText
          TitleFont.Height = -11
          TitleFont.Name = 'Tahoma'
          TitleFont.Style = []
        end
        object DBGrid9: TDBGrid
          Left = 0
          Top = 83
          Width = 795
          Height = 142
          Align = alTop
          DataSource = srcGK
          TabOrder = 1
          TitleFont.Charset = DEFAULT_CHARSET
          TitleFont.Color = clWindowText
          TitleFont.Height = -11
          TitleFont.Name = 'Tahoma'
          TitleFont.Style = []
        end
        object DBGrid18: TDBGrid
          Left = 0
          Top = 238
          Width = 795
          Height = 142
          Align = alTop
          DataSource = srcIL
          TabOrder = 2
          TitleFont.Charset = DEFAULT_CHARSET
          TitleFont.Color = clWindowText
          TitleFont.Height = -11
          TitleFont.Name = 'Tahoma'
          TitleFont.Style = []
        end
        object DBGrid11: TDBGrid
          Left = 0
          Top = 393
          Width = 795
          Height = 142
          Align = alTop
          DataSource = srcPG
          TabOrder = 3
          TitleFont.Charset = DEFAULT_CHARSET
          TitleFont.Color = clWindowText
          TitleFont.Height = -11
          TitleFont.Name = 'Tahoma'
          TitleFont.Style = []
        end
        object DBGrid12: TDBGrid
          Left = 0
          Top = 703
          Width = 795
          Height = 142
          Align = alTop
          DataSource = srcPA_GK
          TabOrder = 4
          TitleFont.Charset = DEFAULT_CHARSET
          TitleFont.Color = clWindowText
          TitleFont.Height = -11
          TitleFont.Name = 'Tahoma'
          TitleFont.Style = []
        end
        object DBGrid8: TDBGrid
          Left = 0
          Top = 548
          Width = 795
          Height = 142
          Align = alTop
          DataSource = srcPA
          TabOrder = 5
          TitleFont.Charset = DEFAULT_CHARSET
          TitleFont.Color = clWindowText
          TitleFont.Height = -11
          TitleFont.Name = 'Tahoma'
          TitleFont.Style = []
        end
      end
      object TabSheet11: TTabSheet
        Caption = 'TabSheet11'
        ImageIndex = 3
        object TreeView1: TTreeView
          AlignWithMargins = True
          Left = 3
          Top = 3
          Width = 799
          Height = 841
          Align = alClient
          Indent = 19
          TabOrder = 0
        end
      end
      object TabSheet9: TTabSheet
        Caption = 'XML'
        ImageIndex = 3
        object Memo1: TMemo
          AlignWithMargins = True
          Left = 3
          Top = 3
          Width = 799
          Height = 841
          Align = alClient
          Lines.Strings = (
            'Memo1')
          TabOrder = 0
        end
      end
    end
  end
  object tbProp: TClientDataSet
    Aggregates = <>
    Params = <>
    ProviderName = 'xmlProp'
    Left = 304
    Top = 64
    object tbPropxyz: TStringField
      FieldName = 'xyz'
      Size = 22
    end
    object tbPropname: TStringField
      FieldName = 'name'
      Size = 19
    end
  end
  object srcProp: TDataSource
    DataSet = tbProp
    Left = 360
    Top = 64
  end
  object tbRoot: TClientDataSet
    Active = True
    Aggregates = <>
    AggregatesActive = True
    Params = <>
    ProviderName = 'xmlUniLab'
    Left = 304
    Top = 128
    object tbRootprop: TStringField
      FieldName = 'prop'
      Size = 22
    end
    object tbRootname: TStringField
      FieldName = 'name'
      Size = 19
    end
    object tbRootsc: TStringField
      FieldName = 'sc'
      Size = 12
    end
    object tbRootst: TStringField
      FieldName = 'st'
      Size = 13
    end
    object tbRootst_version: TStringField
      FieldName = 'st_version'
      Size = 1
    end
    object tbRootdescription1: TStringField
      FieldName = 'description1'
      Size = 25
    end
    object tbRootshelf_life_val: TStringField
      FieldName = 'shelf_life_val'
      Size = 1
    end
    object tbRootshelf_life_unit: TStringField
      FieldName = 'shelf_life_unit'
      Size = 2
    end
    object tbRootsampling_date: TStringField
      FieldName = 'sampling_date'
      Size = 32
    end
    object tbRootcreation_date: TStringField
      FieldName = 'creation_date'
      Size = 19
    end
    object tbRootcreated_by: TStringField
      FieldName = 'created_by'
      Size = 12
    end
    object tbRootexec_start_date: TStringField
      FieldName = 'exec_start_date'
      Size = 19
    end
    object tbRootexec_end_date: TStringField
      FieldName = 'exec_end_date'
      Size = 32
    end
    object tbRootpriority: TStringField
      FieldName = 'priority'
      Size = 1
    end
    object tbRootlabel_format: TStringField
      FieldName = 'label_format'
      Size = 32
    end
    object tbRootdescr_doc: TStringField
      FieldName = 'descr_doc'
      Size = 32
    end
    object tbRootdescr_doc_version: TStringField
      FieldName = 'descr_doc_version'
      Size = 32
    end
    object tbRootrq: TStringField
      FieldName = 'rq'
      Size = 32
    end
    object tbRootsd: TStringField
      FieldName = 'sd'
      Size = 32
    end
    object tbRootdate1: TStringField
      FieldName = 'date1'
      Size = 32
    end
    object tbRootdate2: TStringField
      FieldName = 'date2'
      Size = 32
    end
    object tbRootdate3: TStringField
      FieldName = 'date3'
      Size = 32
    end
    object tbRootdate4: TStringField
      FieldName = 'date4'
      Size = 32
    end
    object tbRootdate5: TStringField
      FieldName = 'date5'
      Size = 32
    end
    object tbRootallow_any_pp: TStringField
      FieldName = 'allow_any_pp'
      Size = 1
    end
    object tbRootsc_class: TStringField
      FieldName = 'sc_class'
      Size = 32
    end
    object tbRootlog_hs1: TStringField
      FieldName = 'log_hs1'
      Size = 1
    end
    object tbRootlog_hs_details1: TStringField
      FieldName = 'log_hs_details1'
      Size = 1
    end
    object tbRootallow_modify1: TStringField
      FieldName = 'allow_modify1'
      Size = 1
    end
    object tbRootar1: TStringField
      FieldName = 'ar1'
      Size = 1
    end
    object tbRootactive1: TStringField
      FieldName = 'active1'
      Size = 1
    end
    object tbRootlc1: TStringField
      FieldName = 'lc1'
      Size = 2
    end
    object tbRootlc_version1: TStringField
      FieldName = 'lc_version1'
      Size = 1
    end
    object tbRootss1: TStringField
      FieldName = 'ss1'
      Size = 2
    end
    object tbRootauls1: TStringField
      FieldName = 'auls1'
      Size = 32
    end
    object tbRootic: TStringField
      FieldName = 'ic'
      Size = 12
    end
    object tbRooticnode: TStringField
      FieldName = 'icnode'
      Size = 7
    end
    object tbRootip_version: TStringField
      FieldName = 'ip_version'
      Size = 1
    end
    object tbRootdescription2: TStringField
      FieldName = 'description2'
      Size = 25
    end
    object tbRootwinsize_x: TStringField
      FieldName = 'winsize_x'
      Size = 3
    end
    object tbRootwinsize_y: TStringField
      FieldName = 'winsize_y'
      Size = 2
    end
    object tbRootis_protected: TStringField
      FieldName = 'is_protected'
      Size = 1
    end
    object tbRoothidden: TStringField
      FieldName = 'hidden'
      Size = 1
    end
    object tbRootmanually_added: TStringField
      FieldName = 'manually_added'
      Size = 1
    end
    object tbRootnext_ii: TStringField
      FieldName = 'next_ii'
      Size = 32
    end
    object tbRootic_class: TStringField
      FieldName = 'ic_class'
      Size = 32
    end
    object tbRootlog_hs2: TStringField
      FieldName = 'log_hs2'
      Size = 1
    end
    object tbRootlog_hs_details2: TStringField
      FieldName = 'log_hs_details2'
      Size = 1
    end
    object tbRootallow_modify2: TStringField
      FieldName = 'allow_modify2'
      Size = 1
    end
    object tbRootar2: TStringField
      FieldName = 'ar2'
      Size = 1
    end
    object tbRootactive2: TStringField
      FieldName = 'active2'
      Size = 1
    end
    object tbRootlc2: TStringField
      FieldName = 'lc2'
      Size = 2
    end
    object tbRootlc_version2: TStringField
      FieldName = 'lc_version2'
      Size = 1
    end
    object tbRootss2: TStringField
      FieldName = 'ss2'
      Size = 2
    end
    object tbRootauls2: TStringField
      FieldName = 'auls2'
      Size = 32
    end
    object tbRootGK: TDataSetField
      FieldName = 'GK'
      UnNamed = True
    end
    object tbRootPG: TDataSetField
      FieldName = 'PG'
      UnNamed = True
    end
    object tbRootII: TDataSetField
      FieldName = 'II'
      UnNamed = True
    end
  end
  object srcSC: TDataSource
    DataSet = tbRoot
    Left = 360
    Top = 128
  end
  object xmlUniLab: TXMLTransformProvider
    TransformRead.TransformationFile = 'C:\Projekte\LaDIS_Test\Unilab\XML_Dataset\UniLab_ToDp.xtr'
    XMLDataFile = 'C:\Projekte\LaDIS_Test\Unilab\unilab.xml'
    Left = 416
    Top = 128
  end
  object tbGK: TClientDataSet
    Active = True
    Aggregates = <>
    AggregatesActive = True
    DataSetField = tbRootGK
    Params = <>
    Left = 304
    Top = 180
    object tbGKgk: TStringField
      FieldName = 'gk'
      Size = 13
    end
    object tbGKgk_version: TStringField
      FieldName = 'gk_version'
      Size = 32
    end
    object tbGKvalue: TStringField
      FieldName = 'value'
      Size = 7
    end
    object tbGKdescription: TStringField
      FieldName = 'description'
      Size = 25
    end
    object tbGKis_protected: TStringField
      FieldName = 'is_protected'
      Size = 1
    end
    object tbGKvalue_unique: TStringField
      FieldName = 'value_unique'
      Size = 1
    end
    object tbGKsingle_valued: TStringField
      FieldName = 'single_valued'
      Size = 1
    end
    object tbGKnew_val_allowed: TStringField
      FieldName = 'new_val_allowed'
      Size = 1
    end
    object tbGKmandatory: TStringField
      FieldName = 'mandatory'
      Size = 1
    end
    object tbGKvalue_list_tp: TStringField
      FieldName = 'value_list_tp'
      Size = 1
    end
    object tbGKdsp_rows: TStringField
      FieldName = 'dsp_rows'
      Size = 1
    end
  end
  object srcGK: TDataSource
    DataSet = tbGK
    Left = 360
    Top = 180
  end
  object tbPG: TClientDataSet
    Active = True
    Aggregates = <>
    AggregatesActive = True
    DataSetField = tbRootPG
    Params = <>
    Left = 304
    Top = 228
    object tbPGpg: TStringField
      FieldName = 'pg'
    end
    object tbPGpgnode: TStringField
      FieldName = 'pgnode'
      Size = 7
    end
    object tbPGpp_version: TStringField
      FieldName = 'pp_version'
      Size = 7
    end
    object tbPGpp_key1: TStringField
      FieldName = 'pp_key1'
      Size = 32
    end
    object tbPGpp_key2: TStringField
      FieldName = 'pp_key2'
      Size = 32
    end
    object tbPGpp_key3: TStringField
      FieldName = 'pp_key3'
      Size = 32
    end
    object tbPGpp_key4: TStringField
      FieldName = 'pp_key4'
      Size = 32
    end
    object tbPGpp_key5: TStringField
      FieldName = 'pp_key5'
      Size = 32
    end
    object tbPGdescription: TStringField
      FieldName = 'description'
      Size = 25
    end
    object tbPGvalue_f: TStringField
      FieldName = 'value_f'
      Size = 32
    end
    object tbPGvalue_s: TStringField
      FieldName = 'value_s'
      Size = 32
    end
    object tbPGunit: TStringField
      FieldName = 'unit'
      Size = 32
    end
    object tbPGexec_start_date: TStringField
      FieldName = 'exec_start_date'
      Size = 19
    end
    object tbPGexec_end_date: TStringField
      FieldName = 'exec_end_date'
      Size = 32
    end
    object tbPGexecutor: TStringField
      FieldName = 'executor'
      Size = 32
    end
    object tbPGplanned_executor: TStringField
      FieldName = 'planned_executor'
      Size = 32
    end
    object tbPGmanually_entered: TStringField
      FieldName = 'manually_entered'
      Size = 1
    end
    object tbPGassign_date: TStringField
      FieldName = 'assign_date'
      Size = 19
    end
    object tbPGassigned_by: TStringField
      FieldName = 'assigned_by'
      Size = 12
    end
    object tbPGmanually_added: TStringField
      FieldName = 'manually_added'
      Size = 1
    end
    object tbPGformat: TStringField
      FieldName = 'format'
      Size = 32
    end
    object tbPGconfirm_assign: TStringField
      FieldName = 'confirm_assign'
      Size = 1
    end
    object tbPGallow_any_pr: TStringField
      FieldName = 'allow_any_pr'
      Size = 1
    end
    object tbPGnever_create_methods: TStringField
      FieldName = 'never_create_methods'
      Size = 1
    end
    object tbPGdelay: TStringField
      FieldName = 'delay'
      Size = 1
    end
    object tbPGdelay_unit: TStringField
      FieldName = 'delay_unit'
      Size = 2
    end
    object tbPGlog_hs: TStringField
      FieldName = 'log_hs'
      Size = 1
    end
    object tbPGlog_hs_details: TStringField
      FieldName = 'log_hs_details'
      Size = 1
    end
    object tbPGreanalysis: TStringField
      FieldName = 'reanalysis'
      Size = 1
    end
    object tbPGpg_class: TStringField
      FieldName = 'pg_class'
      Size = 32
    end
    object tbPGallow_modify: TStringField
      FieldName = 'allow_modify'
      Size = 1
    end
    object tbPGactive: TStringField
      FieldName = 'active'
      Size = 1
    end
    object tbPGlc: TStringField
      FieldName = 'lc'
      Size = 2
    end
    object tbPGlc_version: TStringField
      FieldName = 'lc_version'
      Size = 1
    end
    object tbPGss: TStringField
      FieldName = 'ss'
      Size = 2
    end
    object tbPGauls: TStringField
      FieldName = 'auls'
      Size = 32
    end
    object tbPGPA: TDataSetField
      FieldName = 'PA'
      UnNamed = True
    end
  end
  object srcPG: TDataSource
    DataSet = tbPG
    Left = 360
    Top = 228
  end
  object tbPA: TClientDataSet
    Active = True
    Aggregates = <>
    DataSetField = tbPGPA
    Params = <>
    Left = 304
    Top = 332
    object tbPApa: TStringField
      FieldName = 'pa'
      Size = 19
    end
    object tbPApanode: TStringField
      FieldName = 'panode'
      Size = 7
    end
    object tbPApr_version: TStringField
      FieldName = 'pr_version'
      Size = 7
    end
    object tbPAdescription1: TStringField
      FieldName = 'description1'
      Size = 25
    end
    object tbPAvalue_f1: TStringField
      FieldName = 'value_f1'
      Size = 32
    end
    object tbPAvalue_s1: TStringField
      FieldName = 'value_s1'
      Size = 32
    end
    object tbPAunit1: TStringField
      FieldName = 'unit1'
      Size = 32
    end
    object tbPAexec_start_date1: TStringField
      FieldName = 'exec_start_date1'
      Size = 19
    end
    object tbPAexec_end_date1: TStringField
      FieldName = 'exec_end_date1'
      Size = 32
    end
    object tbPAexecutor1: TStringField
      FieldName = 'executor1'
      Size = 32
    end
    object tbPAplanned_executor1: TStringField
      FieldName = 'planned_executor1'
      Size = 32
    end
    object tbPAmanually_entered1: TStringField
      FieldName = 'manually_entered1'
      Size = 1
    end
    object tbPAassign_date1: TStringField
      FieldName = 'assign_date1'
      Size = 19
    end
    object tbPAassigned_by1: TStringField
      FieldName = 'assigned_by1'
      Size = 12
    end
    object tbPAmanually_added1: TStringField
      FieldName = 'manually_added1'
      Size = 1
    end
    object tbPAformat1: TStringField
      FieldName = 'format1'
      Size = 32
    end
    object tbPAtd_info: TStringField
      FieldName = 'td_info'
      Size = 1
    end
    object tbPAtd_info_unit: TStringField
      FieldName = 'td_info_unit'
      Size = 2
    end
    object tbPAconfirm_uid: TStringField
      FieldName = 'confirm_uid'
      Size = 1
    end
    object tbPAallow_any_me: TStringField
      FieldName = 'allow_any_me'
      Size = 1
    end
    object tbPAdelay1: TStringField
      FieldName = 'delay1'
      Size = 1
    end
    object tbPAdelay_unit1: TStringField
      FieldName = 'delay_unit1'
      Size = 2
    end
    object tbPAmin_nr_results: TStringField
      FieldName = 'min_nr_results'
      Size = 1
    end
    object tbPAcalc_method: TStringField
      FieldName = 'calc_method'
      Size = 1
    end
    object tbPAcalc_cf: TStringField
      FieldName = 'calc_cf'
      Size = 32
    end
    object tbPAalarm_order: TStringField
      FieldName = 'alarm_order'
      Size = 3
    end
    object tbPAvalid_specsa: TStringField
      FieldName = 'valid_specsa'
      Size = 32
    end
    object tbPAvalid_specsb: TStringField
      FieldName = 'valid_specsb'
      Size = 32
    end
    object tbPAvalid_specsc: TStringField
      FieldName = 'valid_specsc'
      Size = 32
    end
    object tbPAvalid_limitsa: TStringField
      FieldName = 'valid_limitsa'
      Size = 32
    end
    object tbPAvalid_limitsb: TStringField
      FieldName = 'valid_limitsb'
      Size = 32
    end
    object tbPAvalid_limitsc: TStringField
      FieldName = 'valid_limitsc'
      Size = 32
    end
    object tbPAvalid_targeta: TStringField
      FieldName = 'valid_targeta'
      Size = 32
    end
    object tbPAvalid_targetb: TStringField
      FieldName = 'valid_targetb'
      Size = 32
    end
    object tbPAvalid_targetc: TStringField
      FieldName = 'valid_targetc'
      Size = 32
    end
    object tbPAlog_exceptions: TStringField
      FieldName = 'log_exceptions'
      Size = 1
    end
    object tbPAreanalysis1: TStringField
      FieldName = 'reanalysis1'
      Size = 1
    end
    object tbPApa_class: TStringField
      FieldName = 'pa_class'
      Size = 1
    end
    object tbPAlog_hs1: TStringField
      FieldName = 'log_hs1'
      Size = 1
    end
    object tbPAlog_hs_details1: TStringField
      FieldName = 'log_hs_details1'
      Size = 1
    end
    object tbPAallow_modify1: TStringField
      FieldName = 'allow_modify1'
      Size = 1
    end
    object tbPAactive1: TStringField
      FieldName = 'active1'
      Size = 1
    end
    object tbPAlc1: TStringField
      FieldName = 'lc1'
      Size = 2
    end
    object tbPAlc_version1: TStringField
      FieldName = 'lc_version1'
      Size = 1
    end
    object tbPAss1: TStringField
      FieldName = 'ss1'
      Size = 2
    end
    object tbPAspec_set: TStringField
      FieldName = 'spec_set'
      Size = 1
    end
    object tbPAlow_limit: TStringField
      FieldName = 'low_limit'
      Size = 32
    end
    object tbPAhigh_limit: TStringField
      FieldName = 'high_limit'
      Size = 12
    end
    object tbPAlow_spec: TStringField
      FieldName = 'low_spec'
      Size = 32
    end
    object tbPAhigh_spec: TStringField
      FieldName = 'high_spec'
      Size = 32
    end
    object tbPAlow_dev: TStringField
      FieldName = 'low_dev'
      Size = 32
    end
    object tbPArel_low_dev: TStringField
      FieldName = 'rel_low_dev'
      Size = 1
    end
    object tbPAtarget: TStringField
      FieldName = 'target'
      Size = 32
    end
    object tbPAhigh_dev: TStringField
      FieldName = 'high_dev'
      Size = 32
    end
    object tbPArel_high_dev: TStringField
      FieldName = 'rel_high_dev'
      Size = 1
    end
    object tbPAauls1: TStringField
      FieldName = 'auls1'
      Size = 32
    end
    object tbPAme: TStringField
      FieldName = 'me'
      Size = 19
    end
    object tbPAmenode: TStringField
      FieldName = 'menode'
      Size = 7
    end
    object tbPAreanalysis2: TStringField
      FieldName = 'reanalysis2'
      Size = 1
    end
    object tbPAmt_version: TStringField
      FieldName = 'mt_version'
      Size = 7
    end
    object tbPAdescription2: TStringField
      FieldName = 'description2'
      Size = 25
    end
    object tbPAvalue_f2: TStringField
      FieldName = 'value_f2'
      Size = 32
    end
    object tbPAvalue_s2: TStringField
      FieldName = 'value_s2'
      Size = 32
    end
    object tbPAunit2: TStringField
      FieldName = 'unit2'
      Size = 32
    end
    object tbPAexec_start_date2: TStringField
      FieldName = 'exec_start_date2'
      Size = 19
    end
    object tbPAexec_end_date2: TStringField
      FieldName = 'exec_end_date2'
      Size = 32
    end
    object tbPAexecutor2: TStringField
      FieldName = 'executor2'
      Size = 32
    end
    object tbPAlab: TStringField
      FieldName = 'lab'
      Size = 1
    end
    object tbPAeq: TStringField
      FieldName = 'eq'
      Size = 1
    end
    object tbPAeq_version: TStringField
      FieldName = 'eq_version'
      Size = 32
    end
    object tbPAplanned_executor2: TStringField
      FieldName = 'planned_executor2'
      Size = 32
    end
    object tbPAplanned_eq: TStringField
      FieldName = 'planned_eq'
      Size = 32
    end
    object tbPAplanned_eq_version: TStringField
      FieldName = 'planned_eq_version'
      Size = 32
    end
    object tbPAmanually_entered2: TStringField
      FieldName = 'manually_entered2'
      Size = 1
    end
    object tbPAallow_add: TStringField
      FieldName = 'allow_add'
      Size = 1
    end
    object tbPAassign_date2: TStringField
      FieldName = 'assign_date2'
      Size = 19
    end
    object tbPAassigned_by2: TStringField
      FieldName = 'assigned_by2'
      Size = 12
    end
    object tbPAmanually_added2: TStringField
      FieldName = 'manually_added2'
      Size = 1
    end
    object tbPAdelay2: TStringField
      FieldName = 'delay2'
      Size = 1
    end
    object tbPAdelay_unit2: TStringField
      FieldName = 'delay_unit2'
      Size = 2
    end
    object tbPAformat2: TStringField
      FieldName = 'format2'
      Size = 32
    end
    object tbPAaccuracy: TStringField
      FieldName = 'accuracy'
      Size = 8
    end
    object tbPAreal_cost: TStringField
      FieldName = 'real_cost'
      Size = 32
    end
    object tbPAreal_time: TStringField
      FieldName = 'real_time'
      Size = 32
    end
    object tbPAcalibration: TStringField
      FieldName = 'calibration'
      Size = 1
    end
    object tbPAconfirm_complete: TStringField
      FieldName = 'confirm_complete'
      Size = 1
    end
    object tbPAautorecalc: TStringField
      FieldName = 'autorecalc'
      Size = 1
    end
    object tbPAme_result_editable: TStringField
      FieldName = 'me_result_editable'
      Size = 1
    end
    object tbPAnext_cell: TStringField
      FieldName = 'next_cell'
      Size = 32
    end
    object tbPAsop: TStringField
      FieldName = 'sop'
      Size = 32
    end
    object tbPAsop_version: TStringField
      FieldName = 'sop_version'
      Size = 32
    end
    object tbPAplaus_low: TStringField
      FieldName = 'plaus_low'
      Size = 32
    end
    object tbPAplaus_high: TStringField
      FieldName = 'plaus_high'
      Size = 32
    end
    object tbPAwinsize_x: TStringField
      FieldName = 'winsize_x'
      Size = 3
    end
    object tbPAwinsize_y: TStringField
      FieldName = 'winsize_y'
      Size = 2
    end
    object tbPAme_class: TStringField
      FieldName = 'me_class'
      Size = 32
    end
    object tbPAlog_hs2: TStringField
      FieldName = 'log_hs2'
      Size = 1
    end
    object tbPAlog_hs_details2: TStringField
      FieldName = 'log_hs_details2'
      Size = 1
    end
    object tbPAallow_modify2: TStringField
      FieldName = 'allow_modify2'
      Size = 1
    end
    object tbPAar: TStringField
      FieldName = 'ar'
      Size = 1
    end
    object tbPAactive2: TStringField
      FieldName = 'active2'
      Size = 1
    end
    object tbPAlc2: TStringField
      FieldName = 'lc2'
      Size = 2
    end
    object tbPAlc_version2: TStringField
      FieldName = 'lc_version2'
      Size = 1
    end
    object tbPAss2: TStringField
      FieldName = 'ss2'
      Size = 2
    end
    object tbPAreanalysedresult: TStringField
      FieldName = 'reanalysedresult'
      Size = 1
    end
    object tbPAauls2: TStringField
      FieldName = 'auls2'
      Size = 32
    end
    object tbPAmecellls: TStringField
      FieldName = 'mecellls'
      Size = 32
    end
    object tbPAGK: TDataSetField
      FieldName = 'GK'
      UnNamed = True
    end
  end
  object srcPA: TDataSource
    DataSet = tbPA
    Left = 360
    Top = 332
  end
  object tbPA_GK: TClientDataSet
    Active = True
    Aggregates = <>
    DataSetField = tbPAGK
    Params = <>
    Left = 304
    Top = 388
    object tbPA_GKgk: TStringField
      FieldName = 'gk'
      Size = 13
    end
    object tbPA_GKgk_version: TStringField
      FieldName = 'gk_version'
      Size = 32
    end
    object tbPA_GKvalue: TStringField
      FieldName = 'value'
      Size = 7
    end
    object tbPA_GKdescription: TStringField
      FieldName = 'description'
      Size = 25
    end
    object tbPA_GKis_protected: TStringField
      FieldName = 'is_protected'
      Size = 1
    end
    object tbPA_GKvalue_unique: TStringField
      FieldName = 'value_unique'
      Size = 1
    end
    object tbPA_GKsingle_valued: TStringField
      FieldName = 'single_valued'
      Size = 1
    end
    object tbPA_GKnew_val_allowed: TStringField
      FieldName = 'new_val_allowed'
      Size = 1
    end
    object tbPA_GKmandatory: TStringField
      FieldName = 'mandatory'
      Size = 1
    end
    object tbPA_GKvalue_list_tp: TStringField
      FieldName = 'value_list_tp'
      Size = 1
    end
    object tbPA_GKdsp_rows: TStringField
      FieldName = 'dsp_rows'
      Size = 1
    end
  end
  object srcPA_GK: TDataSource
    DataSet = tbPA_GK
    Left = 360
    Top = 380
  end
  object tbIL: TClientDataSet
    Active = True
    Aggregates = <>
    DataSetField = tbRootII
    Params = <>
    Left = 304
    Top = 276
  end
  object srcIL: TDataSource
    DataSet = tbIL
    Left = 360
    Top = 276
  end
  object xmlProp: TXMLTransformProvider
    TransformRead.TransformationFile = 'C:\Projekte\LaDIS_Test\Unilab\XML_Dataset\Property_ToDp.xtr'
    XMLDataFile = 'C:\Projekte\LaDIS_Test\Unilab\unilab.xml'
    Left = 416
    Top = 64
  end
  object XMLDocument1: TXMLDocument
    Active = True
    FileName = 'C:\Projekte\LaDIS_Test\Unilab\Test RW.xml'
    NodeIndentStr = '    '
    Options = [doNodeAutoCreate, doNodeAutoIndent, doAttrNull, doAutoPrefix, doNamespaceDecl]
    Left = 360
    Top = 440
    DOMVendorDesc = 'MSXML'
  end
end
