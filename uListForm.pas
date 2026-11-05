unit uListForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Vcl.StdCtrls, JvExStdCtrls, JvListBox, Vcl.WinXCtrls;

type
  TListExecute = reference to procedure(aListBox: TJvListBox);

  TListForm = class(TForm)
    JvPanel1: TJvPanel;
    JvListBox1: TJvListBox;
    Ok: TButton;
    RelativePanel1: TRelativePanel;
    procedure OkClick(Sender: TObject);
  private
    fExecuteProc: TListExecute;
    { Private-Deklarationen }
  public
    { Public-Deklarationen }
    property ExecuteProc: TListExecute read fExecuteProc write fExecuteProc;
  end;


implementation

{$R *.dfm}

{ TListForm }


procedure TListForm.OkClick(Sender: TObject);
begin
  ExecuteProc(JvListBox1);
end;

end.
