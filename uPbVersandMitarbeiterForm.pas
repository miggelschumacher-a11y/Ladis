unit uPbVersandMitarbeiterForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, uPbVersandManager, Typen, Vcl.StdCtrls, Vcl.Buttons, JvExButtons,
  JvBitBtn, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Data.DB, JvDataSource, Vcl.Grids, Vcl.DBGrids,
  JvExDBGrids, JvDBGrid, JvDBUltimGrid;

type
  TPbVersandMitarbeiterForm = class(TForm)
    srcMitarbeiter: TJvDataSource;
    JvPanel1: TJvPanel;
    JvPanel2: TJvPanel;
    btnAbschluss: TJvBitBtn;
    JvBitBtn2: TJvBitBtn;
    Grid: TJvDBUltimGrid;
    JvBitBtn1: TJvBitBtn;
    JvBitBtn3: TJvBitBtn;
    procedure JvBitBtn1Click(Sender: TObject);
    procedure JvBitBtn3Click(Sender: TObject);
    procedure btnAbschlussClick(Sender: TObject);
    procedure GridDrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure GridGetCellParams(Sender: TObject; Field: TField; AFont: TFont; var Background: TColor; Highlight: Boolean);
    procedure FormShow(Sender: TObject);
    procedure srcMitarbeiterDataChange(Sender: TObject; Field: TField);
  private
    fPbVersandManager: TPbVersandManager;
    fAutoSelectAnwender: Boolean;
    function isAnwender: Boolean;
    procedure OnAftershow(var Msg : TMessage); message cOnAfterShow;
  public
    constructor Create(aOwner: TComponent; aPbVersandManager: TPbVersandManager);
    {{
    Falls es Versanddaten gibt, wird ein Fenster geöffnet, das versendete, aber noch nicht abgeschlossene,
    Daten von allen Anwendern zeigt.
    Der Benutzer kann auswählen, von welchen Anwendern er die Versanddaten abschließen möchte.
    }
    class procedure StaticShow(aOwner: TComponent; aPbVersandManager: TPbVersandManager); static;
  end;

implementation


uses Calls, Sonstig, uPbVersand, uPbAbschlussForm, uDBGridExtras;

{
******************************************************************************************************************************************************************************************************************************************** TPbVersandMitarbeiterForm *********************************************************************************************************************************************************************************************************************************************
}
constructor TPbVersandMitarbeiterForm.Create(aOwner: TComponent; aPbVersandManager: TPbVersandManager);
begin
 inherited Create(aOwner);
  fPbVersandManager := aPbVersandManager;
  fAutoSelectAnwender := true;
//  Grid.AlternateRowColor := cAlternateRowColor;
end;

procedure TPbVersandMitarbeiterForm.btnAbschlussClick(Sender: TObject);
var
  i : integer;
begin
  fPbVersandManager.AbschlussMitarbeiterNr.Clear;
  if (Grid.SelectedRows.Count = 0)
  then fPbVersandManager.AbschlussMitarbeiterNr.Add(IntToStr(Zugriff.Nummer))
  else begin
    for i := 0 to Grid.SelectedRows.Count-1
    do begin
      Grid.DataSource.DataSet.GotoBookmark(Grid.SelectedRows[i]);
      fPbVersandManager.AbschlussMitarbeiterNr.Add(Grid.DataSource.DataSet.FieldByName('Nummer').AsString);
    end;
  end;
  TPbAbschlussForm.StaticShow(Owner,fPbVersandManager, TPbVersandStatus.pbvsVersendet);
end;

procedure TPbVersandMitarbeiterForm.FormShow(Sender: TObject);
begin
  PostMessage(Handle, cOnAfterShow, 0,0);
end;

procedure TPbVersandMitarbeiterForm.GridDrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  TDBGridExtras.StaticDrawRow(Grid,Rect,Column.Field, Typen.cActiveRowBk,State,[]);
end;

procedure TPbVersandMitarbeiterForm.GridGetCellParams(Sender: TObject; Field: TField; AFont: TFont; var Background: TColor; Highlight: Boolean);
begin
  if Grid.SelectedRows.CurrentRowSelected
  then begin
    aFont.Color := clBlue;
  end
  else begin
    if isAnwender
    then fAutoSelectAnwender := false;

    if (Grid.DataSource.DataSet.RecordCount > 1)
    then aFont.Color := clGray;
  end;
end;

function TPbVersandMitarbeiterForm.isAnwender: Boolean;
begin
  result := false;
  if srcMitarbeiter.Dataset.Active
  then  result := SameText(srcMitarbeiter.DataSet.FieldByName('Vorname').AsString, Strip(Zugriff.Vorname))
                  and SameText(srcMitarbeiter.DataSet.FieldByName('Nachname').AsString, Strip(Zugriff.Nachname));
end;

procedure TPbVersandMitarbeiterForm.JvBitBtn1Click(Sender: TObject);
begin
  Grid.SelectAll;
end;

procedure TPbVersandMitarbeiterForm.JvBitBtn3Click(Sender: TObject);
begin
  Grid.UnselectAll;
end;

procedure TPbVersandMitarbeiterForm.OnAftershow(var Msg : TMessage);
begin
  srcMitarbeiterDataChange(nil, nil);
end;

procedure TPbVersandMitarbeiterForm.srcMitarbeiterDataChange(Sender: TObject; Field: TField);
begin
  if not Assigned(Field)
  and fAutoSelectAnwender
  and isAnwender
  and Assigned(Grid.DataSource.DataSet)
  and Grid.DataSource.DataSet.Active
  then Grid.SelectedRows.CurrentRowSelected := true;
end;

{{
Falls es Versanddaten gibt, wird ein Fenster geöffnet, das versendete, aber noch nicht abgeschlossene,
Daten von allen Anwendern zeigt.
Der Benutzer kann auswählen, von welchen Anwendern er die Versanddaten abschließen möchte.
}
class procedure TPbVersandMitarbeiterForm.StaticShow(aOwner: TComponent; aPbVersandManager: TPbVersandManager);
var
  mPbVersandMitarbeiterForm: TPbVersandMitarbeiterForm;
begin
  mPbVersandMitarbeiterForm := TPbVersandMitarbeiterForm.Create(aOwner, aPbVersandManager);
  try
    aPbVersandManager.LadeMitarbeiter(mPbVersandMitarbeiterForm.srcMitarbeiter);
    if mPbVersandMitarbeiterForm.srcMitarbeiter.DataSet.IsEmpty then begin
      LadisMessage('Zurzeit sind keine Abschluß-Daten vorhanden!', mtInformation);
      exit;
    end;
    mPbVersandMitarbeiterForm.ShowModal;
  finally
    mPbVersandMitarbeiterForm.Free;
  end;
end;

{$R *.dfm}

end.
