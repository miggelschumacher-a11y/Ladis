unit uParaBrow;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Data.DB, Vcl.DBCtrls, JvDBControls, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid,
  uParameterDB, uKundeDB, Typen, Vcl.StdCtrls, JvExStdCtrls, JvHtControls, uKundeBrow, Vcl.Mask, JvExMask, JvToolEdit, JvMaskEdit,
  uParaTeilBrow, uStringlistEx, SyncObjs, JvMemoryDataset, JvEdit;

type
  TParameterBrow = class(TForm)
    btnKunde: TButton;
    btnSpeichern: TButton;
    btnTeile: TButton;
    edKundeNr: TJvMaskEdit;
    grdPara: TJvDBGrid;
    Label1: TLabel;
    lblFirma: TLabel;
    navPara: TJvDBNavigator;
    Panel1: TPanel;
    Panel2: TPanel;
    srcKunde: TDataSource;
    srcPara: TDataSource;
    edKundeParaNr: TJvEdit;
    Label2: TLabel;
    procedure btnKundeClick(Sender: TObject);
    procedure btnSpeichernClick(Sender: TObject);
    procedure btnTeileClick(Sender: TObject);
    procedure edKundeNrKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure grdParaKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure grdParaKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure navParaBeforeAction(Sender: TObject; Button: TNavigateBtn);
    procedure edKundeNrExit(Sender: TObject);
    procedure edKundeParaNrChange(Sender: TObject);
    procedure grdParaDrawColumnCell(Sender: TObject; const Rect: TRect;
      DataCol: Integer; Column: TColumn; State: TGridDrawState);
    function grdParaCheckIfBooleanField(Grid: TJvDBGrid; Field: TField;
      var StringForTrue, StringForFalse: string): Boolean;
  private
    fDestUebernahmeListe: TStringlistEx;
    fGesichertInDB: Boolean;
    fKundeDB: TKundeDB;
    fLock: TCriticalSection;
    fParameterDB: TParameterDB;
    fParaTeilBrow: TParaTeilBrow;
    procedure OnAfterPost(aDataset: TDataset);
    procedure OnAftershow(var Msg : TMessage); message cOnAfterShow;
    procedure OnBeforePost(aDataset: TDataset);
    procedure OnKundeSelected(var Msg : TMessage); message cOnKundeSelected;
    procedure OnNewRecord(aDataset: TDataset);
    procedure OnParaEintragen(var Msg : TMessage); message cOnParaEintragen;
    procedure OnParaUebernehmen(var Msg : TMessage); message cOnParaSenden;
    procedure ZeilenNummerieren(aDataset: TDataset);
  public
    function CheckSpeichern: Boolean;
    procedure LadeKunde;
    function LadeParameter(aKundeNr: Integer; aCheckAenderungen: Boolean = true): Boolean;
    procedure SaveToDB(aParameterListe, aFehler: TStringlistEx);
    class procedure ShowPara; static;
  end;

implementation

uses
  Funktion, Calls, Sonstig, Data.Win.ADODB, uDBGridExtras;

{
************************************************************************************************************************************************************************************************************************************************** TParameterBrow **************************************************************************************************************************************************************************************************************************************************
}
procedure TParameterBrow.btnKundeClick(Sender: TObject);
begin
  CheckSpeichern();
  TKundenBrow.StaticBrowse(Handle, not cMultiSelect);
end;

procedure TParameterBrow.btnSpeichernClick(Sender: TObject);
var
  mInfo : TStringlistEx;
  mKundeNr : Integer;
begin
  mKundeNr := ValI(edKundeNr.Text);

  if (mKundeNr = 0) then
  begin
    LadisMessage('Es ist kein Kunde ausgewählt!');
    exit;
  end;

   if not fKundeDB.SucheKunde(mKundeNr) then
   begin
     LadisMessage(Format('Kunde %d nicht gefunden!',[mKundeNr]));
     exit;
   end;

  if(grdPara.DataSource.DataSet.State in [dsInsert,dsEdit]) then
    grdPara.DataSource.DataSet.Post;

  if fGesichertInDB then
  begin
    LadisMessage('Es gibt keine Änderungen!');
    exit;
  end;

  mInfo := TStringlistEx.Create;
  try
    fGesichertInDB := fParameterDB.CommitToDB(mKundeNr, mInfo);

    if(mInfo.Count > 0)then
      LadisMessage(mInfo.Text);

    LadeParameter(mKundeNr, false);
  finally
    mInfo.Free;
  end;
end;

procedure TParameterBrow.btnTeileClick(Sender: TObject);
begin
  if (ValI(edKundeNr.Text) = 0) then
  begin
    LadisMessage('Es ist kein Kunde ausgewählt!');
    exit;
  end;

  if fParaTeilBrow.Visible then
    fParaTeilBrow.BringToFront
  else
    fParaTeilBrow.Show;
end;

function TParameterBrow.CheckSpeichern: Boolean;
begin
  result := true;
  if fGesichertInDB then
    exit;

  if(MessageDlg('Änderungen speichern?', mtConfirmation, [mbYes, mbNo], 0) = mrYes) then
  begin
    btnSpeichern.Click;
  end
  else
    result := false;
end;

procedure TParameterBrow.edKundeNrExit(Sender: TObject);
begin
  if edKundeNr.Modified then
    LadeKunde;
  edKundeNr.Modified := false;
end;

procedure TParameterBrow.edKundeNrKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key in [VK_RETURN, VK_TAB]) and edKundeNr.Modified then
  begin
    LadeKunde;
  end;
end;

procedure TParameterBrow.edKundeParaNrChange(Sender: TObject);
begin
  if not Assigned(grdPara.DataSource.Dataset)
  or not grdPara.DataSource.Dataset.Active then
    exit;

  grdPara.DataSource.DataSet.Filtered := false;
  grdPara.DataSource.DataSet.Filter := 'KundeParaNr = ' +  QuotedStr('*' + Trim(edKundeParaNr.Text) + '*');
  grdPara.DataSource.DataSet.Filtered := Trim(edKundeParaNr.Text) <> '';
  grdPara.Refresh;
end;

procedure TParameterBrow.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TParameterBrow.FormCreate(Sender: TObject);
begin
  if (Main.prpDevMode)
  then fParameterDB := TParameterDB.Create(Main.prpConnectionString02)
  else fParameterDB := TParameterDB.Create(Main.prpConnectionString01);

  if (Main.prpDevMode)
  then fKundeDB := TKundeDB.Create(Main.prpConnectionString02)
  else fKundeDB := TKundeDB.Create(Main.prpConnectionString01);

  grdPara.AlternateRowColor := Typen.cAlternateRowColor;

  fDestUebernahmeListe := TStringlistEx.Create;
  fKundeDB.MsgWin := Handle;
  fParaTeilBrow := TParaTeilBrow.Create(Self);
  fLock := TCriticalSection.Create;
end;

procedure TParameterBrow.FormDestroy(Sender: TObject);
begin
  fDestUebernahmeListe.Free;
  fParameterDB.Free;
  fKundeDB.Free;
  fLock.Free;
end;

procedure TParameterBrow.FormShow(Sender: TObject);
begin
  PostMessage(Handle,cOnAfterShow,0,0);
end;

function TParameterBrow.grdParaCheckIfBooleanField(Grid: TJvDBGrid;
  Field: TField; var StringForTrue, StringForFalse: string): Boolean;
begin
  if(Field.FieldName = 'NurTextID')
  then begin
    result := true;
    StringForTrue := '1';
    StringForFalse := '0';
  end;
end;

procedure TParameterBrow.grdParaDrawColumnCell(Sender: TObject;
  const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  TDBGridExtras.StaticDrawRow(grdPara,Rect,Column.Field, Typen.cActiveRowBk,State,['NurTextID']);
end;

procedure TParameterBrow.grdParaKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if  (not (grdPara.DataSource.DataSet.State in [dsEdit,dsInsert]))
  and (Key in [VK_SHIFT, VK_CONTROL])
  then begin
    grdPara.Options := grdPara.Options + [dgRowSelect] - [dgConfirmDelete];
    grdPara.MultiSelect := true;
  end;
end;

procedure TParameterBrow.grdParaKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key in [VK_SHIFT, VK_CONTROL])
  then begin
    grdPara.MultiSelect := false;
    grdPara.Options := grdPara.Options - [dgRowSelect, dgConfirmDelete] + [dgEditing];
  end;
end;

procedure TParameterBrow.LadeKunde;
var
  mNummer : Integer;
begin
  TryStrToInt(edKundeNr.Text, mNummer);
  if(mNummer = 0)then
    exit;

  CheckSpeichern();
  fKundeDB.LadeKunde(mNummer,TADOLockType.ltOptimistic);
  edKundeNr.Modified := false;
end;

function TParameterBrow.LadeParameter(aKundeNr: Integer; aCheckAenderungen: Boolean = true): Boolean;
begin
  result := true;

  if aCheckAenderungen and (aKundeNr > 0) then
    CheckSpeichern();

  if Assigned(srcPara.DataSet) then
  begin
    srcPara.DataSet.AfterPost := nil;
    srcPara.DataSet.AfterDelete := nil;
  end;

  fParameterDB.LadeKundenPara(aKundeNr, srcPara);
  ZeilenNummerieren(srcPara.DataSet);
  srcPara.DataSet.OnNewRecord := onNewRecord;
  srcPara.DataSet.BeforePost := OnBeforePost;
  srcPara.DataSet.AfterPost := OnAfterPost;
  srcPara.DataSet.AfterDelete := OnAfterPost;
  fGesichertInDB := true;
  if (aKundeNr > 0)and srcPara.Dataset.IsEmpty then
  begin
    LadisMessage('Für den Kunden sind noch keine Parameter eingetragen!');
    result := false;
  end;
end;

procedure TParameterBrow.navParaBeforeAction(Sender: TObject; Button: TNavigateBtn);
var
  mFrage : string;
  I: Integer;
begin
  if (Button = TNavigateBtn.nbDelete) then
  begin
    try

      if (grdPara.SelectedRows.Count > 0) then
        mFrage := 'Auswahl löschen?'
      else
        mFrage := 'Datensatz löschen?';

      if (MessageDlg(mFrage,mtConfirmation,[mbYes, mbNo], 0, mbNo) = mrNo ) then
        exit;

      if (grdPara.SelectedRows.Count = 0) then
        grdPara.SelectedRows.CurrentRowSelected := true;

      for I := 0 to grdPara.SelectedRows.Count-1 do
      begin
        if(grdPara.DataSource.DataSet.FieldByName('ID').AsInteger = 0)then
          grdPara.DataSource.DataSet.Delete
        else
        begin
          grdPara.DataSource.DataSet.GotoBookmark(grdPara.SelectedRows[i]);
          grdPara.SelectedRows.CurrentRowSelected := false;
          grdPara.DataSource.DataSet.Edit;
          grdPara.DataSource.DataSet['Status'] := Integer(TKundeParaStatus.kpsGeloescht);
          grdPara.DataSource.DataSet.Post;
        end;//else
      end;
    finally
      abort;
    end;
  end;

  if (Button = TNavigateBtn.nbRefresh) then
  begin
    try
      if grdPara.DataSource.DataSet.State in [dsInsert, dsEdit] then
        grdPara.DataSource.DataSet.Post;


      LadeParameter(ValI(edKundeNr.Text));
    finally
      abort;
    end;
  end;
end;

procedure TParameterBrow.OnAfterPost(aDataset: TDataset);
begin
  ZeilenNummerieren(aDataset);
  fGesichertInDB := false;
end;

procedure TParameterBrow.OnAftershow(var Msg : TMessage);
begin
  Application.ProcessMessages;
  LadeParameter(0);
end;

procedure TParameterBrow.OnBeforePost(aDataset: TDataset);
begin
  srcPara.DataSet['KundeNummer'] := edKundeNr.Text;
end;

procedure TParameterBrow.OnKundeSelected(var Msg : TMessage);
var
  mKundeDataset : TDataset;
  mKundeNr: integer;
  mFirma: string;
begin
  try
    try
      mKundeDataset := TDataset(Msg.WParam);
      if (mKundeDataset.IsEmpty) then
      begin
        LadisMessage('Kunde ist nicht vorhanden');
        exit;
      end;

      mKundeNr := mKundeDataset.FieldByName('Nummer').AsInteger;
      lblFirma.Caption := mKundeDataset.FieldByName('Firma').AsString;
      edKundeNr.Text := mKundeDataset.FieldByName('Nummer').AsString;
    finally
      ReplyMessage(0);
    end;

    LadeParameter(mKundeNr, false);
  except
    on E : Exception do
      LadisMessage(E.Message);
  end;
end;

procedure TParameterBrow.OnNewRecord(aDataset: TDataset);
begin
  srcPara.DataSet['ID'] := 0;
  srcPara.DataSet['KundeNummer'] := edKundeNr.Text;
  srcPara.DataSet['Status'] := Integer(TKundeParaStatus.kpsExistiert);
  srcPara.DataSet['NurTextID'] := 0;
end;

procedure TParameterBrow.OnParaEintragen(var Msg : TMessage);
var
  mKundenParameter : TStringlistEx;
  mFehler: TStringlistEx;
  I: Integer;
begin
  mFehler := TStringlistEx.Create;
  fLock.Acquire;
  try
    for I := 0 to fDestUebernahmeListe.count-1 do
    begin
      mKundenParameter := TStringlistEx(fDestUebernahmeListe.Objects[i]);
      fParameterDB.UebernehmeParameter(mKundenParameter, mFehler);
    end; //for
  finally
    fLock.Release;
    mFehler.Free;
  end;
end;

procedure TParameterBrow.OnParaUebernehmen(var Msg : TMessage);
var
  mSrcUebernahmeListe : TStringlistEx;
  mSrcUebernahmeZeile : TStringlistEx;
  mDestUebernahmeZeile: TStringlistEx;
  I: Integer;
begin
  fLock.Acquire;
  try
    fDestUebernahmeListe.Clear;
    mSrcUebernahmeListe := TStringlistEx(Msg.WParam);
    for I := 0 to mSrcUebernahmeListe.count-1 do
    begin
      mSrcUebernahmeZeile := TStringlistEx(mSrcUebernahmeListe.Objects[i]);
      mDestUebernahmeZeile := TStringlistEx.Create;
      mDestUebernahmeZeile.Values['KundeNr'] := edKundeNr.Text;
      mDestUebernahmeZeile.Values['BezeichnungD'] := mSrcUebernahmeZeile.Values['BezeichnungD'];
      mDestUebernahmeZeile.Values['LadisBezeichnung'] := mSrcUebernahmeZeile.Values['BezeichnungD'];
      mDestUebernahmeZeile.Values['MaxWertGruen'] := mSrcUebernahmeZeile.Values['MaxWertGruen'];
      mDestUebernahmeZeile.Values['MaxWertGelb'] := mSrcUebernahmeZeile.Values['MaxWertGelb'];
      mDestUebernahmeZeile.Values['MaxWertNb'] := mSrcUebernahmeZeile.Values['MaxWertNb'];
      mDestUebernahmeZeile.Values['MaxWertNn'] := mSrcUebernahmeZeile.Values['MaxWertNn'];
      fDestUebernahmeListe.AddObject('Dummy',mDestUebernahmeZeile);
    end; //for
  finally
    fLock.Release;
  end;
  PostMessage(Handle, cOnParaEintragen, 0, 0);
end;

procedure TParameterBrow.SaveToDB(aParameterListe, aFehler: TStringlistEx);
begin
end;

class procedure TParameterBrow.ShowPara;
var
  I: Integer;
begin
  for I := 0 to Screen.FormCount-1 do
  begin
    if (Screen.Forms[i] is TParameterBrow) then
    begin
      Screen.Forms[i].BringToFront;
      exit;
    end;
  end;

  TParameterBrow.Create(Application).Show();
end;

procedure TParameterBrow.ZeilenNummerieren(aDataset: TDataset);
var
  mZeile : integer;
  mBm : TBookmark;
begin
  mZeile := 1;
  mBm := aDataset.GetBookmark;
  aDataset.AfterPost := nil;
  aDataset.DisableControls;
  try
    aDataset.First;
    while not aDataset.Eof do
    begin
      if(TKundeParaStatus(aDataset.FieldByName('Status').AsInteger) = TKundeParaStatus.kpsExistiert)then
      begin
        aDataset.Edit;
        aDataset['Zeile'] := mZeile;
        aDataset.Post;
        Inc(mZeile);
      end;
      aDataset.Next;
    end;
    aDataset.GotoBookmark(mBm);
  finally
    aDataset.AfterPost := OnAfterPost;
    aDataset.EnableControls;
  end;
end;





{$R *.dfm}

end.
