object PB_PrepVersandf: TPB_PrepVersandf
  Left = 0
  Top = 0
  Caption = 'PB_PrepVersandF'
  ClientHeight = 603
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
  OnCreate = FormCreate
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object Panel1: TPanel
    AlignWithMargins = True
    Left = 10
    Top = 10
    Width = 921
    Height = 593
    Margins.Left = 10
    Margins.Top = 10
    Margins.Right = 10
    Margins.Bottom = 0
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object Panel2: TPanel
      Left = 0
      Top = 552
      Width = 921
      Height = 41
      Align = alBottom
      BevelOuter = bvNone
      Caption = 'Panel2'
      TabOrder = 0
      object Button1: TButton
        Left = 8
        Top = 6
        Width = 75
        Height = 25
        Caption = 'Button1'
        TabOrder = 0
      end
    end
    object Panel3: TPanel
      Left = 0
      Top = 0
      Width = 921
      Height = 303
      Align = alTop
      BevelOuter = bvNone
      Caption = 'Panel3'
      TabOrder = 1
      object DBGrid1: TDBGrid
        Left = 0
        Top = 41
        Width = 921
        Height = 262
        Align = alClient
        DataSource = srcEmail
        TabOrder = 0
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -11
        TitleFont.Name = 'Tahoma'
        TitleFont.Style = []
        OnColExit = DBGrid1ColExit
        OnDrawColumnCell = DBGrid1DrawColumnCell
        OnKeyPress = DBGrid1KeyPress
        Columns = <
          item
            Expanded = False
            FieldName = 'OK'
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'Email'
            Visible = True
          end>
      end
      object Panel5: TPanel
        Left = 0
        Top = 0
        Width = 921
        Height = 41
        Align = alTop
        Caption = 'Panel5'
        TabOrder = 1
      end
      object chbEmailOk: TDBCheckBox
        Left = 232
        Top = 144
        Width = 41
        Height = 17
        DataField = 'OK'
        DataSource = srcEmail
        TabOrder = 2
        ValueChecked = '1'
        ValueUnchecked = '0'
        Visible = False
      end
    end
    object Panel4: TPanel
      Left = 0
      Top = 303
      Width = 921
      Height = 249
      Align = alClient
      BevelOuter = bvNone
      Caption = 'Panel4'
      TabOrder = 2
      object DBGrid2: TDBGrid
        Left = 0
        Top = 41
        Width = 921
        Height = 208
        Align = alClient
        DataSource = srcDateien
        TabOrder = 0
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -11
        TitleFont.Name = 'Tahoma'
        TitleFont.Style = []
        OnColExit = DBGrid2ColExit
        OnDrawColumnCell = DBGrid2DrawColumnCell
      end
      object Panel6: TPanel
        Left = 0
        Top = 0
        Width = 921
        Height = 41
        Align = alTop
        Caption = 'Panel6'
        TabOrder = 1
      end
      object chbDateiOk: TDBCheckBox
        Left = 192
        Top = 104
        Width = 97
        Height = 17
        DataField = 'OK'
        DataSource = srcDateien
        TabOrder = 2
        ValueChecked = '1'
        ValueUnchecked = '0'
        Visible = False
      end
    end
  end
  object srcEmail: TDataSource
    DataSet = PB_VersandData.cdEmail
    Left = 112
    Top = 104
  end
  object srcDateien: TDataSource
    DataSet = PB_VersandData.cdEmail
    Left = 112
    Top = 168
  end
end
