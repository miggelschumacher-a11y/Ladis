unit BemerkungText;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Bemerkung, Typen;

type
  TBemerkungTextForm = class(TForm)
    InfoLabel: TLabel;
    TextFeld: TMemo;
    OkButton: TButton;
    cbBlockieren: TCheckBox;
    procedure FormCreate(Sender: TObject);
    procedure OkButtonClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormActivate(Sender: TObject);
    procedure cbBlockierenClick(Sender: TObject);
  private
    { Private-Deklarationen }
  public
    { Public-Deklarationen }
    Data : ProbenType;
    ReadOnly : boolean;
    Create : boolean;
  end;

var
  BemerkungTextForm: TBemerkungTextForm;

implementation

{$R *.dfm}


procedure TBemerkungTextForm.cbBlockierenClick(Sender: TObject);
begin
  TextFeld.ReadOnly:=cbBlockieren.Checked;
  OkButton.Enabled:=not cbBlockieren.Checked;
end;

procedure TBemerkungTextForm.FormActivate(Sender: TObject);
begin
  TextFeld.ReadOnly:=ReadOnly;
  cbBlockieren.Checked:=true;

  TextFeld.Text:=BemerkungFileOpen(Data, Create);

  if ReadOnly then
  begin
    cbBlockieren.Enabled:=false;
  end
  else
  begin
    cbBlockieren.Enabled:=true;
  end;
  TextFeld.ReadOnly:=cbBlockieren.Checked;
  OkButton.Enabled:=not cbBlockieren.Checked;
end;

procedure TBemerkungTextForm.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  Action := caHide;

  if not ReadOnly
  and not cbBlockieren.Checked
  then BemerkungFileSave(Data, TextFeld.Text);
end;

procedure TBemerkungTextForm.FormCreate(Sender: TObject);
begin
  TextFeld.ReadOnly:=true;
  cbBlockieren.Checked:=true;
end;

procedure TBemerkungTextForm.OkButtonClick(Sender: TObject);
begin
  if not ReadOnly
  and not cbBlockieren.Checked
  then BemerkungFileSave(Data, TextFeld.Text);
end;

end.
