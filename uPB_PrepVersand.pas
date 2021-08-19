unit uPB_PrepVersand;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.Grids, Vcl.DBGrids,
  Vcl.StdCtrls,uPB_VersandData, Data.DB, Typen, Vcl.DBCtrls;

type
  TPB_PrepVersandf = class(TForm)
    Panel1: TPanel;
    Panel2: TPanel;
    Panel3: TPanel;
    Panel4: TPanel;
    DBGrid1: TDBGrid;
    DBGrid2: TDBGrid;
    Panel5: TPanel;
    Panel6: TPanel;
    Button1: TButton;
    srcEmail: TDataSource;
    srcDateien: TDataSource;
    chbEmailOk: TDBCheckBox;
    chbDateiOk: TDBCheckBox;
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure DBGrid1DrawColumnCell(Sender: TObject; const Rect: TRect;
      DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure DBGrid1ColExit(Sender: TObject);
    procedure DBGrid1KeyPress(Sender: TObject; var Key: Char);
    procedure DBGrid2DrawColumnCell(Sender: TObject; const Rect: TRect;
      DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure DBGrid2ColExit(Sender: TObject);
  private
    FprpPI: Integer;
    FVersandData : TPB_VersandData;
    FprpKundeNummer: Integer;
    FprpAnalysenListe: TStrings;
    procedure DrawCheckBox(aGrid : TDbGrid; aDataCol : Integer; aColumn : TColumn; aCheckBox : TDbCheckBox; aRect : TRect; aState: TGridDrawState);
    { Private-Deklarationen }
  public
    { Public-Deklarationen }
   class procedure ShowPB_PrepVersand(aPI, aKundeNummer : Integer; aAnalysenListe : TStrings);static;
   procedure OnAftershow(var Msg : TMessage);message cOnAfterShow;
   property prpPI : Integer read FprpPI write FprpPI;
   property prpAnalysenListe : TStrings read FprpAnalysenListe write FprpAnalysenListe;
   property prpKundeNummer : Integer read FprpKundeNummer write FprpKundeNummer;
  end;

implementation

{$R *.dfm}

{ TPB_PrepVersandf }

procedure TPB_PrepVersandf.DBGrid1ColExit(Sender: TObject);
begin
  if DBGrid1.SelectedField.FieldName = chbEmailOk.DataField then
  begin
    chbEmailOk.Visible := False
  end;
end;

procedure TPB_PrepVersandf.DBGrid1DrawColumnCell(Sender: TObject;
  const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  DrawCheckBox(TDbGrid(Sender),DataCol,Column,chbEmailOk,Rect,State);
end;

procedure TPB_PrepVersandf.DrawCheckBox(aGrid : TDbGrid; aDataCol : Integer; aColumn : TColumn; aCheckBox : TDbCheckBox; aRect : TRect; aState: TGridDrawState);
const IsChecked : array[Boolean] of Integer = (DFCS_BUTTONCHECK, DFCS_BUTTONCHECK or DFCS_CHECKED);
var
  DrawState: Integer;
  DrawRect: TRect;
begin
  if (gdFocused in aState) then
  begin
    if (aColumn.Field.FieldName = aCheckBox.DataField) then
    begin
      aCheckBox.Left := aRect.Left + aGrid.Left + 2;
      aCheckBox.Top := aRect.Top + aGrid.top + 2;
      aCheckBox.Width := aRect.Right - aRect.Left;
      aCheckBox.Height := aRect.Bottom - aRect.Top;
      aCheckBox.Visible := True;
    end
  end
  else
  begin
    if (aColumn.Field.FieldName = aCheckBox.DataField) then
    begin
      DrawRect := aRect;
      InflateRect( DrawRect,-1,-1);
      DrawState := ISChecked[aColumn.Field.AsBoolean];
      aGrid.Canvas.FillRect(aRect);
      DrawFrameControl(aGrid.Canvas.Handle, DrawRect,DFC_BUTTON, DrawState);
    end;
  end;

  if (not aGrid.DataSource.DataSet.FieldByName(aCheckBox.DataField).AsBoolean)and (aColumn.Field.FieldName <> aCheckBox.DataField) then
  begin
    aGrid.Canvas.Font.Color := clGray;
    aGrid.Canvas.FillRect(aRect);
    aGrid.DefaultDrawColumnCell(aRect, aDataCol, aColumn, aState);
  end;
end;

procedure TPB_PrepVersandf.DBGrid1KeyPress(Sender: TObject; var Key: Char);
begin
  if (key = Chr(9)) then
    Exit;
  if (DBGrid1.SelectedField.FieldName = chbEmailOk.DataField) then
    begin
    chbEmailOk.SetFocus;
    SendMessage(chbEmailOk.Handle, WM_Char, word(Key), 0);
  end;
end;

procedure TPB_PrepVersandf.DBGrid2ColExit(Sender: TObject);
begin
  if DBGrid2.SelectedField.FieldName = chbDateiOk.DataField then
  begin
    chbDateiOk.Visible := False
  end;
end;

procedure TPB_PrepVersandf.DBGrid2DrawColumnCell(Sender: TObject;
  const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  DrawCheckBox(TDbGrid(Sender),DataCol,Column,chbDateiOk,Rect,State);
end;

procedure TPB_PrepVersandf.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TPB_PrepVersandf.FormCreate(Sender: TObject);
begin
  FVersandData := TPB_VersandData.Create(self);
  FVersandData.cdEmail.Open;
  FVersandData.cdDatei.Open;
  srcEmail.DataSet := FVersandData.cdEmail;
  srcDateien.DataSet := FVersandData.cdDatei;
end;

procedure TPB_PrepVersandf.FormShow(Sender: TObject);
begin
  PostMessage(handle,cOnAfterShow,0,0);
end;

procedure TPB_PrepVersandf.OnAftershow(var Msg: TMessage);
begin
  FVersandData.FuelleEmailAdressen(prpKundeNummer);
end;

class procedure TPB_PrepVersandf.ShowPB_PrepVersand(aPI, aKundeNummer : Integer; aAnalysenListe : TStrings);
var
  mPrepVersand : TPB_PrepVersandf;
begin
  mPrepVersand := TPB_PrepVersandf.Create(Application);
  mPrepVersand.prpPI := aPI;
  mPrepVersand.prpKundeNummer := aKundeNummer;
  mPrepVersand.prpAnalysenListe := aAnalysenListe;
  mPrepVersand.Show();
end;

end.
