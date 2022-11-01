unit uImportVonGlims;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics, Typen,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.StdCtrls, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid, JvExStdCtrls, JvGroupBox, JvMemo, Vcl.ExtDlgs;

type
  TImportVonGlims = class(TForm)
    Button1: TButton;
    chbMesswerteUeberschreiben: TCheckBox;
    chbKundenUeberschreiben: TCheckBox;
    chbProbenUeberschreiben: TCheckBox;
    chbAnsprechpartnerUeberschreiben: TCheckBox;
    chbProbePruefauftragUeberschreiben: TCheckBox;
    grpMesswerte: TJvGroupBox;
    grpKunden: TJvGroupBox;
    grpProben: TJvGroupBox;
    grpAnsprechpartner: TJvGroupBox;
    grpProbePruefauftrag: TJvGroupBox;
    mmInfo: TJvMemo;
    Panel1: TPanel;
    Panel2: TPanel;
    Panel3: TPanel;
    Panel4: TPanel;
    SaveTextFileDialog1: TSaveTextFileDialog;
    Button2: TButton;
    grpPruef: TJvGroupBox;
    chbPruefUeberschreiben: TCheckBox;
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  protected
    procedure ImportAusGLIMS(var Message: TMessage); message cOnImportAusGLIMS;
  public
    class procedure StaticImport; static;
  end;


implementation

{$R *.dfm}

uses
  Funktion,uGlimsAktion, Calls;

{
************************************************************************************************************************************************************************************************************************************************* TImportVonGlims **************************************************************************************************************************************************************************************************************************************************
}
procedure TImportVonGlims.Button1Click(Sender: TObject);
const cAutoSaveProtokoll = true;
const cSendFehlerMail = true;
var
  mConnStr : string;
begin
//  if not grpKunden.Checked
//  and not grpAnsprechpartner.Checked
//  and not grpMesswerte.Checked
//  and not grpProben.Checked
//  and not grpPruef.Checked
//  and not grpProbePruefauftrag.Checked then
//  begin
//    LadisMessage('Sie haben nichts ausgewählt!');
//    exit;
//  end;
//
//  if (MessageDlg('Import starten?', mtConfirmation, [mbYes, mbNo], 0) = mrNo) then
//    exit;
//
//  mmInfo.Lines.Clear;
//
//  if Main.prpDevMode then
//    mConnStr := Main.prpConnectionString02
//  else
//    mConnStr := Main.prpConnectionString01;
//
//  if grpKunden.Checked then
//    TGlimsAktion.StaticImport(TGlimsAktion.TAktion.impKunde,
//                              mConnStr,
//                              Handle,
//                              chbKundenUeberschreiben.Checked,
//                              not cSendFehlerMail);
//
//  if grpAnsprechpartner.Checked then
//    TGlimsAktion.StaticImport(TGlimsAktion.TAktion.impAnsprechPartner,
//                              mConnStr,
//                              Handle,
//                              chbAnsprechpartnerUeberschreiben.Checked,
//                              not cSendFehlerMail);
//
//  // impProben muss vor impMesswerte laufen.
//  if grpProben.Checked then
//    TGlimsAktion.StaticImport(TGlimsAktion.TAktion.impProbe,
//                              mConnStr,
//                              Handle,
//                              chbProbenUeberschreiben.Checked,
//                              not cSendFehlerMail);
//
//  if grpProbePruefauftrag.Checked then
//    TGlimsAktion.StaticImport(TGlimsAktion.TAktion.impProbePruefauftrag,
//                              mConnStr,
//                              Handle,
//                              chbProbePruefauftragUeberschreiben.Checked,
//                              not cSendFehlerMail);
//  // impPruef muss vor impMesswerte laufen.
//  if grpPruef.Checked then
//    TGlimsAktion.StaticImport(TGlimsAktion.TAktion.impPruef,
//                              mConnStr,
//                              Handle,
//                              chbPruefUeberschreiben.Checked,
//                              not cSendFehlerMail);
//
//  if grpMesswerte.Checked then
//    TGlimsAktion.StaticImport(TGlimsAktion.TAktion.impMesswerte,
//                              mConnStr,
//                              Handle,
//                              chbMesswerteUeberschreiben.Checked,
//                              not cSendFehlerMail);
end;

procedure TImportVonGlims.Button2Click(Sender: TObject);
begin
  if (mmInfo.Lines.Count = 0) then
  begin
    LadisMessage('Das Protokoll ist leer!');
    exit;
  end;

  if SaveTextFileDialog1.Execute then
    mmInfo.Lines.SaveToFile(SaveTextFileDialog1.FileName);
end;

procedure TImportVonGlims.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TImportVonGlims.ImportAusGLIMS(var Message: TMessage);
begin
  mmInfo.Lines.Add(String(Message.WParam));
end;

class procedure TImportVonGlims.StaticImport;
var
  I: Integer;
begin
  for I := 0 to Screen.FormCount-1 do
  begin
    if (Screen.Forms[i] is TImportVonGlims) then
    begin
      Screen.Forms[i].BringToFront;
      exit;
    end;
  end;

  TImportVonGlims.Create(Application).Show;
end;

end.
