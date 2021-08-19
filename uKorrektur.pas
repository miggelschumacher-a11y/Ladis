unit uKorrektur;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Buttons, Typen;

type
  TKorrektur = class(TForm)
    Panel1: TPanel;
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    lbPI: TLabel;
    lbAnalyse: TLabel;
    grpStatus: TRadioGroup;
    grpErgebnis: TRadioGroup;
    chbOriginal: TCheckBox;
    grpAnalyseStatus: TRadioGroup;
    procedure FormShow(Sender: TObject);
    procedure BitBtn2Click(Sender: TObject);
  private
    { Private-Deklarationen }
    fProbe: ProbenType;
    fZeilenNr: integer;
    procedure Korrigiere();
    procedure OnAftershow(var Msg : TMessage);message cOnAfterShow;
  public
    { Public-Deklarationen }
    constructor CreateEx(aOwner : TComponent; aProbe : ProbenType; aZeilenNr : integer);
    property Probe: ProbenType read fProbe;
  end;

var
  Korrektur: TKorrektur;

implementation

{$R *.dfm}

{ TKorrektur }

uses
  Calls,Sonstig;

procedure TKorrektur.BitBtn2Click(Sender: TObject);
begin
  if MessageDlg('Mit diesen Werten weiter?',mtConfirmation,[mbYes,mbNo],0) = mrYes then
  begin
    fProbe.PruefAuftrag[fZeilenNr].Status := grpAnalyseStatus.ItemIndex;
    fProbe.PruefAuftrag[fZeilenNr].PruefErgebnis := grpErgebnis.ItemIndex;
    fProbe.Gesamtergebnis := grpStatus.ItemIndex;
    fProbe.Abgeschlossen := grpStatus.ItemIndex;
  end;
end;

constructor TKorrektur.CreateEx(aOwner : TComponent; aProbe: ProbenType; aZeilenNr: integer);
begin
  inherited Create(aOwner);
  fProbe := aProbe;
  fZeilenNr := aZeilenNr;
end;

procedure TKorrektur.FormShow(Sender: TObject);
begin
  PostMessage(Handle, cOnAfterShow, 0,0);
end;


procedure TKorrektur.Korrigiere();
begin
  lbPI.Caption := 'PI ' +  GetPiKey(fProbe.PIDat,fProbe.PILfd);
  lbAnalyse.Caption := 'Analyse ' + IntToStr(fProbe.PruefAuftrag[fZeilenNr].Art) + ' aus Zeile: '+IntToStr(fZeilenNr);
  grpStatus.ItemIndex := fProbe.Gesamtergebnis;
  grpErgebnis.ItemIndex := fProbe.PruefAuftrag[fZeilenNr].PruefErgebnis;
  grpAnalyseStatus.ItemIndex := fProbe.PruefAuftrag[fZeilenNr].Status;
end;

procedure TKorrektur.OnAftershow(var Msg: TMessage);
begin
  Korrigiere;
end;

end.
