object ListForm: TListForm
  Left = 0
  Top = 0
  Caption = 'Liste abarbeiten'
  ClientHeight = 443
  ClientWidth = 340
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  TextHeight = 15
  object JvPanel1: TJvPanel
    AlignWithMargins = True
    Left = 10
    Top = 0
    Width = 320
    Height = 433
    Margins.Left = 10
    Margins.Top = 0
    Margins.Right = 10
    Margins.Bottom = 10
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    ExplicitLeft = 192
    ExplicitTop = 184
    ExplicitWidth = 185
    ExplicitHeight = 41
    object JvListBox1: TJvListBox
      Left = 0
      Top = 0
      Width = 320
      Height = 392
      Align = alClient
      ItemHeight = 15
      Background.FillMode = bfmTile
      Background.Visible = False
      TabOrder = 0
      ExplicitLeft = 264
      ExplicitTop = 224
      ExplicitWidth = 121
      ExplicitHeight = 97
    end
    object RelativePanel1: TRelativePanel
      Left = 0
      Top = 392
      Width = 320
      Height = 41
      ControlCollection = <
        item
          Control = Ok
          AlignBottomWithPanel = True
          AlignHorizontalCenterWithPanel = True
          AlignLeftWithPanel = True
          AlignRightWithPanel = False
          AlignTopWithPanel = False
          AlignVerticalCenterWithPanel = True
        end>
      Align = alBottom
      BevelOuter = bvNone
      TabOrder = 1
      ExplicitTop = 0
      DesignSize = (
        320
        41)
      object Ok: TButton
        Left = 122
        Top = 8
        Width = 75
        Height = 25
        Anchors = []
        Caption = 'Ok'
        TabOrder = 0
        OnClick = OkClick
      end
    end
  end
end
