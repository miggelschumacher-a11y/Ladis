unit uVorblattManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uVorblattForm,dVorblatt, dAnalyseVorblatt;

type
  TVorblattManager = class(TObject)
  private
    fAnalyseVorblattDB: TAnalyseVorblattDB;
    fVorblattDB: TVorblattDB;
  public
    constructor Create;
    class procedure StaticShowVorblatt(aOkButtonVisible: Boolean; aAnalyseID, aAnalyseVorblattID: Integer; aShowModal: Boolean; aCallerHandle: Integer; const aCaption: string; aAfterOkClick: TAfterOkClick = nil); static;
    function LadeVorblattKategoriePerID(aID: Integer; aLoadImg: Boolean = false): TVorblattKategorie;
    class function StaticLadeVorblattKategoriePerID(aID: Integer; aLoadImg: Boolean = false): TVorblattKategorie; static;
  end;


implementation



{
************************************************************************************************************************************************************************************************************************************************* TVorblattManager *************************************************************************************************************************************************************************************************************************************************
}
constructor TVorblattManager.Create;
begin
  fAnalyseVorblattDB := TAnalyseVorblattDB.Create(Application);
  fVorblattDB := TVorblattDB.Create(Application);
end;

function TVorblattManager.LadeVorblattKategoriePerID(aID: Integer; aLoadImg: Boolean = false): TVorblattKategorie;
begin
  result := fVorblattDB.LadeVorblattKategoriePerID(aID, aLoadImg);
end;

class function TVorblattManager.StaticLadeVorblattKategoriePerID(aID: Integer; aLoadImg: Boolean = false): TVorblattKategorie;
var

  mVorblattManager: TVorblattManager;
begin
  mVorblattManager := TVorblattManager.Create();
  try
    result := mVorblattManager.LadeVorblattKategoriePerID(aID,aLoadImg);
  finally
    mVorblattManager.Free;
  end;
end;

class procedure TVorblattManager.StaticShowVorblatt(aOkButtonVisible: Boolean; aAnalyseID, aAnalyseVorblattID: Integer; aShowModal: Boolean; aCallerHandle: Integer; const aCaption: string; aAfterOkClick: TAfterOkClick = nil);
var
  I: Integer;
  mVorblattForm: TVorblattForm;
begin
  for I := 0 to Screen.FormCount - 1
  do begin
    if ((Screen.Forms[i] is TVorblattForm)
    and (TVorblattForm(Screen.Forms[i]).CallerHandle = aCallerHandle))
    then begin
      Screen.Forms[i].WindowState := TWindowState.wsNormal;
      Screen.Forms[i].BringToFront;
      exit;
    end;//if
  end;

  mVorblattForm := TVorblattForm.Create(nil);
  mVorblattForm.AnalyseID := aAnalyseID;
  mVorblattForm.AnalyseVorblattID := aAnalyseVorblattID;
  mVorblattForm.AfterOkClick := aAfterOkClick;
  mVorblattForm.pnBottom.Visible := aOkButtonVisible;
  mVorblattForm.btnOk.Visible := aOkButtonVisible;
  mVorblattForm.Caption := aCaption;
  mVorblattForm.CallerHandle := aCallerHandle;

  if(aShowModal)
  then mVorblattForm.ShowModal
  else mVorblattForm.Show;
end;



end.
