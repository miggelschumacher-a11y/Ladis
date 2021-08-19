object WrkStnStop: TWrkStnStop
  Left = 0
  Top = 0
  Caption = 'Workstation stoppen'
  ClientHeight = 184
  ClientWidth = 299
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  PixelsPerInch = 96
  TextHeight = 13
  object Label1: TLabel
    Left = 24
    Top = 32
    Width = 212
    Height = 13
    Caption = 'Welche Arbeitsstation soll gestoppt werden:'
  end
  object cbWrkStation: TComboBox
    Left = 24
    Top = 59
    Width = 177
    Height = 21
    TabOrder = 0
  end
  object btnOk: TButton
    Left = 135
    Top = 144
    Width = 75
    Height = 25
    Caption = 'Ok'
    TabOrder = 1
    OnClick = btnOkClick
  end
  object btnAbbrechen: TButton
    Left = 216
    Top = 144
    Width = 75
    Height = 25
    Caption = 'Abbrechen'
    TabOrder = 2
    OnClick = btnAbbrechenClick
  end
  object btnStopAlle: TButton
    Left = 8
    Top = 144
    Width = 75
    Height = 25
    Caption = 'Alle stoppen'
    TabOrder = 3
    Visible = False
    OnClick = btnAlleStoppenClick
  end
end
