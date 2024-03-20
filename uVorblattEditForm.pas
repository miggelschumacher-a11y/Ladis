unit uVorblattEditForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,Typen,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Vcl.StdCtrls, JvExStdCtrls, JvCombobox, JvEdit, JvExControls, JvSpeedButton;

type
  TVorblattEditForm = class(TForm)
    JvPanel1: TJvPanel;
    pnBottom: TJvPanel;
    pnTop: TJvPanel;
    pnMiddle: TJvPanel;
    lbVorblatt: TLabel;
    Label1: TLabel;
    dlgOpen: TOpenDialog;
    cmbKategorie: TJvComboBox;
    edVorblattname: TJvEdit;
    JvSpeedButton1: TJvSpeedButton;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    { Private-Deklarationen }
    procedure OnAftershow(var Msg : TMessage); message cOnAfterShow;
  public
    { Public-Deklarationen }
  end;


implementation

uses
  Sonstig, dVorblatt;

{$R *.dfm}

procedure TVorblattEditForm.FormCreate(Sender: TObject);
begin
  dlgOpen.InitialDir := IncludeTrailingBackslash(NormDirVz)+'Vorblätter';
end;

procedure TVorblattEditForm.FormShow(Sender: TObject);
begin
  PostMessage(Handle, cOnAfterShow, 0,0);
end;

procedure TVorblattEditForm.OnAftershow(var Msg: TMessage);
begin
  TVorblattDB.StaticFuelleKategorieListe(cmbKategorie.Items);
end;

end.
