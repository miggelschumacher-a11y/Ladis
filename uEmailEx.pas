unit uEmailEx;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Data.DB, JvDataSource, Vcl.DBCtrls, JvDBControls,
  Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid, JvDBUltimGrid, uMailManager, Typen, Vcl.StdCtrls, JvExStdCtrls, JvCombobox, Data.Bind.EngExt, Vcl.Bind.DBEngExt, System.Rtti, System.Bindings.Outputs, Vcl.Bind.Editors, Data.Bind.Components, Data.Bind.DBScope;

type
  TEmailExForm = class(TForm)
    JvPanel1: TJvPanel;
    pnMiddle: TJvPanel;
    grdEmail: TJvDBUltimGrid;
    JvDBNavigator1: TJvDBNavigator;
    srcEmail: TJvDataSource;
    JvPanel2: TJvPanel;
    Label1: TLabel;
    Label2: TLabel;
    cmbEmail: TJvComboBox;
    cmbKategorie: TJvComboBox;
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    function grdEmailCheckIfBooleanField(Grid: TJvDBGrid; Field: TField; var StringForTrue, StringForFalse: string): Boolean;
    procedure grdEmailDrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure JvDBNavigator1BeforeAction(Sender: TObject; Button: TNavigateBtn);
    procedure cmbEmailChange(Sender: TObject);
  private
    fMailManager: TMailManager;
    procedure BeforeDelete(aDataset: TDataset);
    procedure BeforePost(aDataset: TDataset);
    procedure OnNewRecord(aDataset: TDataset);
    procedure OnAftershow(var Msg : TMessage); message cOnAfterShow;
  public
    property MailManager: TMailManager read fMailManager write fMailManager;
  end;

implementation


uses uEMail, uException, uDBGridExtras, Calls;

{
*************************************************************************************************************************************************************************************************************************************************** TEmailExForm ***************************************************************************************************************************************************************************************************************************************************
}

procedure TEmailExForm.BeforeDelete(aDataset: TDataset);
begin
  MailManager.LoescheAdresse(srcEmail.Dataset.FieldByName('ID').AsInteger);
end;

procedure TEmailExForm.BeforePost(aDataset: TDataset);
var
  mLocateID: Integer;
begin
  mLocateID := MailManager.IU_Versand(srcEmail.Dataset.FieldByName('EmailTyp').AsString,
                                      srcEmail.Dataset.FieldByName('Email').AsString,
                                      srcEmail.Dataset.FieldByName('Aktiv').AsInteger,
                                      srcEmail.Dataset.FieldByName('KundeNummer').AsInteger,
                                      srcEmail.Dataset.FieldByName('AngelegtAm').AsDatetime,
                                      srcEmail.Dataset.FieldByName('AngelegtVon').AsString,
                                      srcEmail.Dataset.FieldByName('ID').AsInteger
                                      );

  PostMessage(Handle, cOnAfterShow,mLocateID,0);
  Application.ProcessMessages;
  raise EStill.Create;
end;

procedure TEmailExForm.cmbEmailChange(Sender: TObject);
var
  s : string;
begin
  s := '';
  srcEmail.DataSet.Filtered := false;
  if(Trim(cmbEmail.Text) <> '')
  then s := Format('(Email = %s)',[QuotedStr(cmbEmail.Text)]);

  if(Trim(cmbKategorie.Text) <> '')
  then begin
    if( s = '')
    then s := Format('(EmailTyp = %s)',[QuotedStr(cmbKategorie.Text)])
    else s := s + Format(' and (EmailTyp = %s)',[QuotedStr(cmbKategorie.Text)]);
  end;//if

  srcEmail.DataSet.Filter := Trim(s);
  srcEmail.DataSet.Filtered := (srcEmail.DataSet.Filter <> '');
end;

procedure TEmailExForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TEmailExForm.FormCreate(Sender: TObject);
begin
  fMailManager := TMailManager.Create;
  grdEMail.AlternateRowColor := cAlternateRowColor;
  TEmail.StaticFuelleKategorienListe(cmbKategorie.Items);
  cmbKategorie.Items[0] := '';
  cmbKategorie.ItemIndex := 0;
end;

procedure TEmailExForm.FormDestroy(Sender: TObject);
begin
  fMailManager.Free;
end;

procedure TEmailExForm.FormShow(Sender: TObject);
begin
  PostMessage(Handle, cOnAfterShow,0,1);
end;

function TEmailExForm.grdEmailCheckIfBooleanField(Grid: TJvDBGrid; Field: TField; var StringForTrue, StringForFalse: string): Boolean;
begin
  result := false;
  if SameText(Field.FieldName, 'Aktiv')
  then begin
    result := true;
    StringForTrue := '1';
    StringForFalse := '0';
  end;
end;

procedure TEmailExForm.grdEmailDrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  TDBGridExtras.StaticDrawRow(grdEmail,Rect,Column.Field, Typen.cActiveRowBk,State,['Aktiv']);
end;

procedure TEmailExForm.JvDBNavigator1BeforeAction(Sender: TObject; Button: TNavigateBtn);
var
  mDelID: integer;
  mLocateID: Integer;
begin
  if(Button = nbDelete)
  then begin
    try
      if not LadisJaNein('Datensatz löschen?')
      then exit;
      srcEmail.Dataset.DisableControls;
      mDelID := srcEmail.Dataset.FieldByName('ID').AsInteger;
      srcEmail.Dataset.Next;
      mLocateID := srcEmail.Dataset.FieldByName('ID').AsInteger;
      if(srcEmail.Dataset.Eof)
      then begin
        srcEmail.Dataset.Prior;
        if(not srcEmail.Dataset.Bof)
        then mLocateID := srcEmail.Dataset.FieldByName('ID').AsInteger
        else mLocateID := 0;
      end; //if
      MailManager.LoescheAdresse(mDelID);
      PostMessage(Handle, cOnAfterShow,mLocateID,0);
      srcEmail.Dataset.EnableControls;
    finally
      raise EStill.Create;
    end;
  end;//if
end;

procedure TEmailExForm.OnAftershow(var Msg : TMessage);
var
  mEmailListe: TStringList;
  mOrgOnChangedEmail: TNotifyEvent;
begin
  if(Msg.LParam = 1)
  then fMailManager.LadeVersandBCC(
                                    // Wird nur beim Öffnen des Fensters ausgeführt
                                    procedure(aEmailDataset: TDataset)
                                    var
                                      I: Integer;
                                    begin
                                      srcEmail.Dataset := aEmailDataset;
                                      aEmailDataset.onNewRecord := OnNewRecord;
                                      aEmailDataset.BeforePost := BeforePost;
                                      for I := 0 to grdEmail.Columns.Count - 1
                                      do begin
                                        if(grdEmail.Columns[i].FieldName = 'EmailTyp')
                                        then begin
                                          TEmail.StaticFuelleKategorienListe(grdEmail.Columns[i].PickList);
                                          break;
                                        end;//if
                                      end;//for


                                    end
                                    )
  else fMailManager.LadeVersandBCC();

  mOrgOnChangedEmail := cmbEmail.OnChange;
  cmbEmail.OnChange := nil;
  srcEmail.Dataset.DisableControls;
  srcEmail.Dataset.First;
  mEmailListe:= TStringList.Create;
  try
    mEmailListe.Sorted := true;
    mEmailListe.Duplicates := TDuplicates.dupIgnore;
    while not srcEmail.Dataset.Eof
    do begin
      mEmailListe.Add(srcEmail.Dataset.FieldByName('Email').AsString);
      srcEmail.Dataset.Next;
    end;//while
    mEmailListe.Sorted := false;
    mEmailListe.Insert(0,'');
    cmbEmail.Items.Clear;
    cmbEmail.Items.AddStrings(mEmailListe);
  finally
    mEmailListe.Free;
  end;
  srcEmail.Dataset.First;
  srcEmail.Dataset.EnableControls;
  cmbEmail.OnChange := mOrgOnChangedEmail;
  cmbEmail.OnChange(nil);

  if(Msg.WParam > 0)
  then srcEmail.Dataset.Locate('ID',Msg.WParam,[]);
end;

procedure TEmailExForm.OnNewRecord(aDataset: TDataset);
begin
  aDataset['EmailTyp'] := 'Keine'; // TEmail.cEmailTyp[TEmail.TEmailTyp.VersandBCC];
  aDataset['Aktiv'] := 0;
end;


{$R *.dfm}

end.




