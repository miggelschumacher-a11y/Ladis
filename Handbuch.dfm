object HandbuchEingabe: THandbuchEingabe
  Left = 367
  Top = 415
  Caption = 'Handbuch-Eingabe (nur zur Programmierung)'
  ClientHeight = 354
  ClientWidth = 728
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = False
  OnCreate = FormCreate
  PixelsPerInch = 96
  TextHeight = 13
  object Label1: TLabel
    Left = 614
    Top = 11
    Width = 70
    Height = 13
    Caption = 'Druck-X-Offset'
  end
  object Label2: TLabel
    Left = 614
    Top = 35
    Width = 70
    Height = 13
    Caption = 'Druck-Y-Offset'
  end
  object Label3: TLabel
    Left = 8
    Top = 3
    Width = 57
    Height = 13
    Caption = 'Dateiname :'
  end
  object EndButton: TButton
    Left = 656
    Top = 336
    Width = 75
    Height = 25
    Caption = 'Ende'
    TabOrder = 0
    OnClick = EndButtonClick
  end
  object FettEinButton: TButton
    Left = 616
    Top = 56
    Width = 57
    Height = 25
    Caption = 'fett ein'
    TabOrder = 1
    OnClick = FettEinButtonClick
  end
  object FettAusButton: TButton
    Left = 673
    Top = 56
    Width = 57
    Height = 25
    Caption = 'fett aus'
    TabOrder = 2
    OnClick = FettAusButtonClick
  end
  object ItalicEinButton: TButton
    Left = 616
    Top = 88
    Width = 57
    Height = 25
    Caption = 'italic ein'
    TabOrder = 3
    OnClick = ItalicEinButtonClick
  end
  object ItalicAusButton: TButton
    Left = 673
    Top = 88
    Width = 57
    Height = 25
    Caption = 'italic aus'
    TabOrder = 4
    OnClick = ItalicAusButtonClick
  end
  object DruckButton: TButton
    Left = 656
    Top = 304
    Width = 75
    Height = 25
    Caption = 'Drucken'
    TabOrder = 5
    OnClick = DruckButtonClick
  end
  object UnterEinButton: TButton
    Left = 616
    Top = 120
    Width = 57
    Height = 25
    Caption = 'unterstr.ein'
    TabOrder = 6
    OnClick = UnterEinButtonClick
  end
  object UnterAusButton: TButton
    Left = 673
    Top = 120
    Width = 57
    Height = 25
    Caption = 'unterstr.aus'
    TabOrder = 7
    OnClick = UnterAusButtonClick
  end
  object SaveButton: TButton
    Left = 673
    Top = 184
    Width = 57
    Height = 25
    Caption = 'Speichern'
    TabOrder = 8
    OnClick = SaveButtonClick
  end
  object BildButton: TButton
    Left = 673
    Top = 152
    Width = 57
    Height = 25
    Caption = 'Bild'
    TabOrder = 9
    OnClick = BildButtonClick
  end
  object Memo: TMemo
    Left = 8
    Top = 32
    Width = 593
    Height = 329
    Lines.Strings = (
      'Memo')
    TabOrder = 10
  end
  object XOffset: TEdit
    Left = 688
    Top = 8
    Width = 41
    Height = 21
    TabOrder = 11
    Text = '3530'
  end
  object YOffset: TEdit
    Left = 688
    Top = 32
    Width = 41
    Height = 21
    TabOrder = 12
    Text = '80'
  end
  object GrossButton: TButton
    Left = 616
    Top = 152
    Width = 57
    Height = 25
    Caption = 'Gr'#246#223'e'
    TabOrder = 13
    OnClick = GrossButtonClick
  end
  object DateiName: TEdit
    Left = 72
    Top = 1
    Width = 297
    Height = 21
    TabOrder = 14
  end
  object LoadButton: TButton
    Left = 616
    Top = 184
    Width = 57
    Height = 25
    Caption = 'Laden'
    TabOrder = 15
    OnClick = LoadButtonClick
  end
end
