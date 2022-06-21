unit uPbAbschlussForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics, uPbVersandManager,Typen,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, uVersandData, Vcl.DBCtrls, JvDBControls, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid, JvDBUltimGrid, Vcl.StdCtrls, Vcl.Buttons, JvExButtons, JvBitBtn, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Data.DB, JvDataSource,
  uPbVersand;

type
  TPbAbschlussForm = class(TForm)
    JvPanel1: TJvPanel;
    JvPanel2: TJvPanel;
    JvPanel3: TJvPanel;
    btnAbschluss: TJvBitBtn;
    JvBitBtn2: TJvBitBtn;
    Grid: TJvDBUltimGrid;
    JvDBNavigator1: TJvDBNavigator;
    srcAbschluss: TJvDataSource;
    JvPanel4: TJvPanel;
    procedure btnAbschlussClick(Sender: TObject);
  private
    fVersandManager: TPbVersandManager;
    fVersandStatus: TPbVersandStatus;
  public
    constructor Create(aOwner: TComponent; aVersandManager: TPbVersandManager);
    class procedure StaticShow(aOwner: TComponent; aVersandManager: TPbVersandManager; aStatus: TPbVersandStatus); static;
    property VersandStatus: TPbVersandStatus read fVersandStatus write fVersandStatus;
  end;


implementation



uses
  Funktion, Sonstig, Calls;

{
************************************************************************************************************************************************************************************************************************************************* TPbAbschlussForm *************************************************************************************************************************************************************************************************************************************************
}
constructor TPbAbschlussForm.Create(aOwner: TComponent; aVersandManager: TPbVersandManager);
begin
  inherited Create(aOwner);
  fVersandManager:= aVersandManager;
end;

procedure TPbAbschlussForm.btnAbschlussClick(Sender: TObject);
begin
  Enabled := false;
  try
    if (VersandStatus = TPbVersandStatus.pbvsNeu)
    then fVersandManager.Versenden
    else if (VersandStatus = TPbVersandStatus.pbvsVersendet)
    then fVersandManager.VersandSpeichern;
  finally
    Enabled := true;
  end;
end;

class procedure TPbAbschlussForm.StaticShow(aOwner: TComponent; aVersandManager: TPbVersandManager; aStatus: TPbVersandStatus);
var
  mPbAbschlussForm: TPbAbschlussForm;
  i : integer;
  d: TDateTime;
  mVersandCheck: TVersandCheck;
begin
  aVersandManager.AbschlussMitarbeiterNr.Clear;
  aVersandManager.AbschlussMitarbeiterNr.Add(IntToStr(Zugriff.Nummer));
  aVersandManager.PrepAbschlussDaten(aStatus);

  if aVersandManager.VersandDatasetDB.IsEmpty then begin
    // Keine Daten
    LadisMessage(['Keine Daten vorhanden!' ], mtInformation);
    exit;
  end;

  mPbAbschlussForm := TPbAbschlussForm.Create(aOwner, aVersandManager);
  try
    if not aVersandManager.PruefeGenehmigungen(aVersandManager.VersandDatasetDB,
                                               true // Alle Fehler aus Dataset löschen
                                               )
    then begin
      PostMessage(aVersandManager.MsgWin,
                  cOnShowPbVersandFehler,
                  Integer(aVersandManager.VersandCheckList),
                  0);
      Application.ProcessMessages;
      exit;
    end;//if

    mPbAbschlussForm.VersandStatus := aStatus;
    // aStatus = TPbVersandStatus.pbvsNeu
    if (aStatus = TPbVersandStatus.pbvsNeu)
    then begin
      mPbAbschlussForm.srcAbschluss.DataSet := aVersandManager.VersandDatasetDB;
      mPbAbschlussForm.Caption := 'Prüfberichte versenden';
      mPbAbschlussForm.btnAbschluss.Caption := 'Versenden';
      for I := 0 to mPbAbschlussForm.Grid.Columns.Count-1
      do begin
        // Der Versender wird ausgeblendet.
        if SameText(mPbAbschlussForm.Grid.Columns[i].FieldName,'Vorname')
        or SameText(mPbAbschlussForm.Grid.Columns[i].FieldName,'Nachname')
        then begin
          mPbAbschlussForm.Grid.Columns[i].Visible := false;
        end; // if
      end;//for
    end
    // aStatus = TPbVersandStatus.pbvsVersendet
    else if (aStatus = TPbVersandStatus.pbvsVersendet)
    then begin
      mPbAbschlussForm.srcAbschluss.DataSet := aVersandManager.ArbeitDataset;
      // Pruefen, ob der Archiv-Ordner in Ordnung ist.
      aVersandManager.PruefeArchivOrdner;
      // Der Dateiname wird ausgeblendet.
      for I := 0 to mPbAbschlussForm.Grid.Columns.Count-1
      do begin
        if SameText(mPbAbschlussForm.Grid.Columns[i].FieldName,'NurDatei')
        then begin
          mPbAbschlussForm.Grid.Columns[i].Visible := false;
          break;
        end; // if
      end;//for
    end;
    mPbAbschlussForm.ShowModal;
  finally
    aVersandManager.VersandDatasetDB.Filtered := false;
    mPbAbschlussForm.Free;
  end;
end;


{$R *.dfm}

end.


