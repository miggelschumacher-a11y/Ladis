unit uHeristoKonfig;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.DBCtrls, Vcl.Grids, Vcl.DBGrids,
  Data.DB, Vcl.ExtCtrls, dHeristo, Typen,  uParameter, Vcl.StdCtrls, Vcl.Mask;

type
  THeristoKonifg = class(TForm)
    Panel1: TPanel;
    Panel2: TPanel;
    Panel3: TPanel;
    srcHeristoPara: TDataSource;
    grdHeristoNr: TDBGrid;
    DBNavigator1: TDBNavigator;
    Panel4: TPanel;
    edHeristoNr: TMaskEdit;
    Label1: TLabel;
    btnPara: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnParaClick(Sender: TObject);
    procedure edHeristoNrChange(Sender: TObject);
    procedure grdHeristoNrTitleClick(Column: TColumn);
  private
    { Private-Deklarationen }
    fHeristoData : THeristoData;
    fPara : TParameter;
    fMsgWin: THandle;
    fOrderByField : String;
    fOrderDesc : Boolean;
    procedure OnAftershow(var Msg : TMessage);message cOnAfterShow;
    procedure OnParameterClosed(var Msg : TMessage);message cOnParameterClosed;
    procedure ParaOkClick(Sender: TObject);
    procedure OnParaDelete(aDataSet : TDataset);
    procedure Lade(const aOrderField : string; aOrderDesc : Boolean; aLocateID : integer = 0);
    procedure SetParaLabel;
  public
    { Public-Deklarationen }
    property MsgWin : THandle read fMsgWin write fMsgWin;
  end;


implementation

{$R *.dfm}

uses
  Calls, Sonstig;

procedure THeristoKonifg.btnParaClick(Sender: TObject);
begin
  if not Assigned(fPara) then
  begin
    fPara := TParameter.Create(self);
    SetParaLabel;
    fPara.Show;
    fPara.MsgWin := Handle;
    fPara.btnOk.OnClick := ParaOkClick;
  end
  else
    fPara.BringToFront;
end;

procedure THeristoKonifg.ParaOkClick(Sender: TObject);
var
  i : integer;
  mInfo : TStringlist;
  mHeristoData : THeristoData;
  mSqPara : TStringlist;
  mParaStr : string;
begin
  mInfo := TStringlist.Create;
  mSqPara := TStringlist.Create;
  mHeristoData := THeristoData.Create(nil);
  try
    if Trim(edHeristoNr.Text) = '' then
    begin
      LadisMessage('Sie haben keine Heristo-Nr. eingetragen!');
      edHeristoNr.SetFocus;
      exit;
    end;

    mParaStr := Trim(fPara.grdPara.DataSource.DataSet.FieldByName('ParaName').AsString);
    if MessageDlg(Format('Parameter "%s" mit Heristo-Nr: "%s" anlegen/ändern?',[mParaStr,edHeristoNr.Text]),mtConfirmation,[mbYes,mbNo],0) = mrYes then
    begin
      BringToFront;
      Application.ProcessMessages;
      try
        if grdHeristoNr.DataSource.DataSet.Locate('HeristoNr',ValI(edHeristoNr.Text),[])then
        begin
          LadisMessage(Format('Parameter "%s" hat schon die Heristo-Nr: "%s"!',[Trim(grdHeristoNr.DataSource.DataSet.FieldByName('ParaName').AsString),edHeristoNr.Text]));
          exit;
        end
        else if grdHeristoNr.DataSource.DataSet.Locate('ParaName',mParaStr,[])then
          grdHeristoNr.DataSource.DataSet.Edit
        else
        begin
          grdHeristoNr.DataSource.DataSet.Insert;
          grdHeristoNr.DataSource.DataSet['ParaName'] := mParaStr;
          grdHeristoNr.DataSource.DataSet['ParaNameEN'] := Trim(fPara.grdPara.DataSource.DataSet.FieldByName('ParaNameEN').AsString);
        end;
        grdHeristoNr.DataSource.DataSet['HeristoNr'] := ValI(edHeristoNr.Text);
        grdHeristoNr.DataSource.DataSet.Post;
        fPara.grdPara.DataSource.DataSet.Edit;
        fPara.grdPara.DataSource.DataSet['HeristoNr'] := ValI(edHeristoNr.Text);
        fPara.grdPara.DataSource.DataSet.Post;
        Lade(fOrderByField,not fOrderDesc, grdHeristoNr.DataSource.DataSet.FieldByName('ID').AsInteger);
      except
        on E : Exception do
        begin
          grdHeristoNr.DataSource.DataSet.Cancel;
          mInfo.Clear;
          if (Pos('IDX_01_HeristoNr',E.Message) > 0) then
          begin
            mSqPara.Clear;
            mSqPara.Values['HeristoNr'] := Trim(edHeristoNr.Text);
            mHeristoData.DoLadeParameter(mSqPara, nil, nil);
            mInfo.Add(Format('Der Parameter: %s',[Trim(mHeristoData.qrPara.FieldByName('ParaName').AsString)]));
            mInfo.Add(Format('hat schon die Heristo-Nummer %s!',[mHeristoData.qrPara.FieldByName('HeristoNr').AsString]));
            LadisMessage(mInfo.Text);
          end
          else
            raise;
        end;
      end;
    end
  finally
    mInfo.Free;
    mSqPara.Free;
    mHeristoData.Free;
  end;
end;


procedure THeristoKonifg.SetParaLabel;
var
  mNr : integer;
begin
  if not Assigned(fPara) then
    exit;

  mNr := ValI(edHeristoNr.Text);
  if mNr > 0 then
    fPara.lbInfo.Caption := Format('Parameter für Heristo-Nr. %d auswählen',[mNr])
  else
    fPara.lbInfo.Caption := 'Parameter für Heristo-Nr. ? auswählen';
end;

procedure THeristoKonifg.edHeristoNrChange(Sender: TObject);
var
  mNr : integer;
begin
  mNr := ValI(edHeristoNr.Text);
  if grdHeristoNr.DataSource.DataSet.Active then
  begin
    grdHeristoNr.DataSource.DataSet.Locate('HeristoNr',mNr,[loPartialKey]);
  end;

  SetParaLabel;
end;

procedure THeristoKonifg.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure THeristoKonifg.FormCreate(Sender: TObject);
begin
  fHeristoData := THeristoData.Create(self);
  fHeristoData.qrPara.BeforeDelete := OnParaDelete;
end;

procedure THeristoKonifg.FormDestroy(Sender: TObject);
begin
  PostMessage(Application.MainFormHandle, cOnHeristoKonfigClosed, 0,0);
end;

procedure THeristoKonifg.FormShow(Sender: TObject);
begin
  PostMessage(Handle, cOnAfterShow ,0,0);
end;

procedure THeristoKonifg.grdHeristoNrTitleClick(Column: TColumn);
begin
  if SameText(fOrderByField,Column.FieldName) then
    fOrderDesc := not fOrderDesc;
  Lade(Column.FieldName,fOrderDesc);

end;

procedure THeristoKonifg.Lade(const aOrderField: string; aOrderDesc : Boolean; aLocateID : integer = 0);
var
  mParaDB : TStringlist;
begin
  mParaDB := TStringlist.Create;
  try
    if aOrderDesc then
      mParaDB.Values['Order01'] := aOrderField + ' desc'
    else
      mParaDB.Values['Order01'] := aOrderField;
    fOrderByField := aOrderField;
    fHeristoData.DoLadeParameter(mParaDB,srcHeristoPara,nil);
    if aLocateID > 0 then
      fHeristoData.qrPara.Locate('ID',aLocateID,[]);
  finally
    mParaDB.Free;
  end;
end;

procedure THeristoKonifg.OnAftershow(var Msg: TMessage);
begin
  Lade('HeristoNr', fOrderDesc);
end;


procedure THeristoKonifg.OnParaDelete(aDataSet: TDataset);
begin
  if Assigned(fPara)and(aDataSet.FieldByName('HeristoNr').AsInteger > 0)then
  begin
    if fPara.grdPara.DataSource.DataSet.Locate('HeristoNr',aDataSet.FieldByName('HeristoNr').AsInteger,[]) then
    begin
      fPara.grdPara.DataSource.DataSet.Edit;
      fPara.grdPara.DataSource.DataSet.FieldByName('HeristoNr').Clear;
      fPara.grdPara.DataSource.DataSet.Post;
      Lade(fOrderByField, fOrderDesc);
    end;
  end;
end;

procedure THeristoKonifg.OnParameterClosed(var Msg: TMessage);
begin
  fPara := nil;
end;

end.
