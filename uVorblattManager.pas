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

class procedure TVorblattManager.StaticShowVorblatt(aOkButtonVisible: Boolean; aAnalyseID, aAnalyseVorblattID: Integer; aShowModal: Boolean; aCallerHandle: Integer; const aCaption: string; aAfterOkClick: TAfterOkClick = nil);
var
  I: Integer;
  mVorblattForm: TVorblattForm;
  // ------------------
  procedure Init(aVorblattForm: TVorblattForm);
  begin
    aVorblattForm.AnalyseID := aAnalyseID;
    aVorblattForm.AnalyseVorblattID := aAnalyseVorblattID;
    aVorblattForm.AfterOkClick := aAfterOkClick;
    aVorblattForm.pnBottom.Visible := aOkButtonVisible;
    aVorblattForm.Caption := aCaption;
    aVorblattForm.CallerHandle := aCallerHandle;
  end;
  // ------------------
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
  Init(mVorblattForm);
  if(aShowModal)
  then mVorblattForm.ShowModal
  else mVorblattForm.Show;
end;



end.
