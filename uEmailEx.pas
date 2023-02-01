unit uEmailEx;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Data.DB, JvDataSource, Vcl.DBCtrls, JvDBControls,
  Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid, JvDBUltimGrid, uMailManager, Typen;

type
  TEmailExForm = class(TForm)
    JvPanel1: TJvPanel;
    pnMiddle: TJvPanel;
    grdEmail: TJvDBUltimGrid;
    JvDBNavigator1: TJvDBNavigator;
    srcEmail: TJvDataSource;
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    function grdEmailCheckIfBooleanField(Grid: TJvDBGrid; Field: TField; var StringForTrue, StringForFalse: string): Boolean;
    procedure grdEmailDrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure JvDBNavigator1BeforeAction(Sender: TObject; Button: TNavigateBtn);
    procedure srcEmailActiveChanged(Sender: TObject);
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
  mLocateID := MailManager.IU_VersandBCC;
  PostMessage(Handle, cOnAfterShow,mLocateID,0);
  raise EStill.Create;
end;

procedure TEmailExForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TEmailExForm.FormCreate(Sender: TObject);
begin
  fMailManager := TMailManager.Create;
  grdEMail.AlternateRowColor := cAlternateRowColor;
end;

procedure TEmailExForm.FormDestroy(Sender: TObject);
begin
  fMailManager.Free;
end;

procedure TEmailExForm.FormShow(Sender: TObject);
begin
  PostMessage(Handle, cOnAfterShow,0,0);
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
begin
  fMailManager.LadeVersandBCC(procedure(aEmailDataset: TDataset)
                              begin
                                srcEmail.Dataset := aEmailDataset;
                                aEmailDataset.onNewRecord := OnNewRecord;
                                aEmailDataset.BeforePost := BeforePost;
                              end
                              );
  if(Msg.WParam > 0)
  then srcEmail.Dataset.Locate('ID',Msg.WParam,[]);
end;

procedure TEmailExForm.OnNewRecord(aDataset: TDataset);
begin
  aDataset['EmailTyp'] := TEmail.cEmailTyp[TEmail.TEmailTyp.VersandBCC];
  aDataset['Aktiv'] := 1;
end;



procedure TEmailExForm.srcEmailActiveChanged(Sender: TObject);
begin

end;

{$R *.dfm}

end.




