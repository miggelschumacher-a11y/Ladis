object HeristoKonifg: THeristoKonifg
  Left = 0
  Top = 0
  Caption = 'Heristo-Konifguration'
  ClientHeight = 604
  ClientWidth = 454
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poDesktopCenter
  OnClose = FormClose
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object Panel1: TPanel
    Left = 0
    Top = 0
    Width = 454
    Height = 604
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object Panel2: TPanel
      AlignWithMargins = True
      Left = 10
      Top = 10
      Width = 434
      Height = 584
      Margins.Left = 10
      Margins.Top = 10
      Margins.Right = 10
      Margins.Bottom = 10
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 0
      object Panel3: TPanel
        Left = 0
        Top = 0
        Width = 434
        Height = 584
        Margins.Left = 10
        Margins.Top = 0
        Margins.Right = 10
        Margins.Bottom = 10
        Align = alClient
        BevelOuter = bvNone
        TabOrder = 0
        object grdHeristoNr: TDBGrid
          Left = 0
          Top = 41
          Width = 434
          Height = 518
          Align = alClient
          DataSource = srcHeristoPara
          Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgConfirmDelete, dgCancelOnExit, dgTitleClick]
          TabOrder = 0
          TitleFont.Charset = DEFAULT_CHARSET
          TitleFont.Color = clWindowText
          TitleFont.Height = -11
          TitleFont.Name = 'Tahoma'
          TitleFont.Style = []
          OnTitleClick = grdHeristoNrTitleClick
          Columns = <
            item
              Expanded = False
              FieldName = 'ID'
              ReadOnly = True
              Visible = True
            end
            item
              Expanded = False
              FieldName = 'ParaName'
              Title.Caption = 'Para-Name'
              Visible = True
            end
            item
              Expanded = False
              FieldName = 'HeristoNr'
              Title.Caption = 'Heristo-Nr.'
              Visible = True
            end>
        end
        object DBNavigator1: TDBNavigator
          Left = 0
          Top = 559
          Width = 434
          Height = 25
          DataSource = srcHeristoPara
          VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast, nbDelete]
          Align = alBottom
          Kind = dbnHorizontal
          TabOrder = 1
        end
        object Panel4: TPanel
          Left = 0
          Top = 0
          Width = 434
          Height = 41
          Align = alTop
          BevelOuter = bvNone
          TabOrder = 2
          object Label1: TLabel
            Left = 0
            Top = 8
            Width = 107
            Height = 23
            Caption = 'Heristo-Nr.'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -19
            Font.Name = 'Tahoma'
            Font.Style = [fsBold]
            ParentFont = False
          end
          object edHeristoNr: TMaskEdit
            Left = 113
            Top = 4
            Width = 74
            Height = 27
            EditMask = '9999;0;_'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -16
            Font.Name = 'Tahoma'
            Font.Style = []
            MaxLength = 4
            ParentFont = False
            TabOrder = 0
            OnChange = edHeristoNrChange
          end
          object btnPara: TButton
            Left = 200
            Top = 6
            Width = 225
            Height = 25
            Caption = 'Parameter f'#252'r Heristo-Nr. ausw'#228'hlen'
            TabOrder = 1
            OnClick = btnParaClick
          end
        end
      end
    end
  end
  object srcHeristoPara: TDataSource
    Left = 160
    Top = 184
  end
end
