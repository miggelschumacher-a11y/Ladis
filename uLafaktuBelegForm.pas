unit uLafaktuBelegForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, Typen,
  JvExtComponent, JvPanel, Data.DB, JvDataSource, Vcl.Grids, Vcl.DBGrids,
  JvExDBGrids, JvDBGrid, JvDBUltimGrid, Vcl.ComCtrls, JvExComCtrls, JvComCtrls,
  uLafaktuManager, Vcl.StdCtrls, JvExStdCtrls, JvCombobox, JvEdit,
  Vcl.ActnList, Vcl.Buttons, JvExButtons, JvBitBtn, JvExControls,
  JvEmbeddedForms, uLafaktuBelegKomplettForm;

type
  TLafaktuBelegForm = class(TForm)
    srcKopf: TJvDataSource;
    JvPanel1: TJvPanel;
    JvPanel2: TJvPanel;
    JvPanel4: TJvPanel;
    tabBeleg: TJvTabControl;
    grdKopf: TJvDBUltimGrid;
    edBelegNr: TJvEdit;
    lbBelegNr: TLabel;
    Label1: TLabel;
    cmbJahr: TJvComboBox;
    btnLadeBelegNr: TJvBitBtn;
    ActionList1: TActionList;
    Action1: TAction;
    JvPanel3: TJvPanel;
    JvEmbeddedFormPanel1: TJvEmbeddedFormPanel;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormShow(Sender: TObject);
    procedure btnLadeBelegNrClick(Sender: TObject);
  private
    fLafaktuBelegKomplettForm: TLafaktuBelegKomplettForm;
    fLafaktuManager: TLafaktuManager;
    procedure OnAftershow(var Msg : TMessage);
    procedure OnLafaktuLoading(var Msg : TMessage);
    procedure WndProc(var msg : TMessage); override;
  public
    property LafaktuManager: TLafaktuManager read fLafaktuManager write fLafaktuManager;
  end;

implementation

uses uLafaktuMemData, Funktion, DateUtils, Calls, uLafaktu;

{$R *.dfm}

{
************************************************************************************************************************************************************************************************************************************************ TLafaktuBelegForm *************************************************************************************************************************************************************************************************************************************************
}
procedure TLafaktuBelegForm.btnLadeBelegNrClick(Sender: TObject);
var
  mBelegNrInt,
  mJahrInt : Integer;
  mBelegTypStr : string;
begin
  if (Trim(edBelegNr.Text) = '')
  then begin
    LadisMessage('Keine Beleg-Nummner!');
    exit;
  end;//if

  TryStrToInt(edBelegNr.Text,mBelegNrInt);
  TryStrToInt(cmbJahr.Text,mJahrInt);

  if not fLafaktuManager.LadeEinenBeleg(mBelegNrInt,
                                        TLafaktuBelegTyp(tabBeleg.TabIndex),
                                        nil, // TLafaktuDoFakturRecordisLocked
                                        nil // TLafaktuDoEFakturFileNotExists;
                                        )
  then begin
     if (TLafaktuBelegTyp(tabBeleg.TabIndex) = TLafaktuBelegTyp.laRechnung)
     then mBelegTypStr := 'Rechnung'
     else mBelegTypStr := 'Gutschrift';

     LadisMessage(Format('Konnte %s-Nr. %d in %d nicht finden!',[mBelegTypStr,mBelegNrInt,mJahrInt]));
  end;
end;

procedure TLafaktuBelegForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TLafaktuBelegForm.FormCreate(Sender: TObject);
var
  I: Integer;
  mJahr: integer;
begin
  fLafaktuManager := TLafaktuManager.Create(Main.CurrentConString,true, Handle);
  srcKopf.DataSet := fLafaktuManager.MemDataKopf;
  grdKopf.SortedField := 'RechungNummer';
  fLafaktuBelegKomplettForm := TLafaktuBelegKomplettForm.Create(self);
  JvEmbeddedFormPanel1.FormLink := fLafaktuBelegKomplettForm.JvEmbeddedFormLink1;

  mJahr := YearOf(now);
  cmbJahr.Items.Clear;
  for I := mJahr downto mJahr-10
  do cmbJahr.Items.Add(IntToStr(i));

  cmbJahr.ItemIndex := 0;
end;

procedure TLafaktuBelegForm.FormDestroy(Sender: TObject);
begin
  fLafaktuManager.Free;
end;

procedure TLafaktuBelegForm.FormShow(Sender: TObject);
begin
  PostMessage(Handle,cOnAftershow, 0, 0);
end;

procedure TLafaktuBelegForm.OnAftershow(var Msg : TMessage);
begin
  fLafaktuManager.DoMemData(true); // true => ClearBrowData
end;

procedure TLafaktuBelegForm.OnLafaktuLoading(var Msg : TMessage);
begin
  if InSendMessage
  then ReplyMessage(1);

  if LadisJaNein(['Faktur-Daten werden geladen!',
                 '',
                 'Aktion abbrechen?'])
  then fLafaktuManager.DoAbbruch(nil);
end;

procedure TLafaktuBelegForm.WndProc(var msg : TMessage);
begin
  case msg.Msg of
    cOnAfterShow : OnAfterShow(msg);
    cOnLafaktuLoading: OnLafaktuLoading(msg);
  end;

  inherited;
end;

end.








