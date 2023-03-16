unit uVorblattManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  dVorblatt, dAnalyseVorblatt;

type
  TVorblattManager = class(TObject)
  private
    fAnalyseVorblattDB: TAnalyseVorblattDB;
    fVorblattDB: TVorblattDB;
  public
    constructor Create;
    class procedure StaticShowVorblatt(aOkButtonVisible: Boolean; aAnalyseID: Integer); static;
  end;


implementation

uses
  uVorblattForm;

{
************************************************************************************************************************************************************************************************************************************************* TVorblattManager *************************************************************************************************************************************************************************************************************************************************
}
constructor TVorblattManager.Create;
begin
  fAnalyseVorblattDB := TAnalyseVorblattDB.Create(Application);
  fVorblattDB := TVorblattDB.Create(Application);
end;

class procedure TVorblattManager.StaticShowVorblatt(aOkButtonVisible: Boolean; aAnalyseID: Integer);
var
  I: Integer;
  mVorblattForm: TVorblattForm;
  // ------------------
  procedure Init(aVorblattForm: TVorblattForm);
  begin
    aVorblattForm.AnalyseID := aAnalyseID;
    aVorblattForm.pnBottom.Visible := aOkButtonVisible;
  end;
  // ------------------
begin
  for I := 0 to Screen.FormCount - 1
  do begin
    if (Screen.Forms[i] is TVorblattForm)
    then begin
      Screen.Forms[i].WindowState := TWindowState.wsNormal;
      Screen.Forms[i].BringToFront;
      Init(Screen.Forms[i] as TVorblattForm);
      exit;
    end;//if
  end;

  mVorblattForm := TVorblattForm.Create(nil);
  Init(mVorblattForm);
  mVorblattForm.Show;
end;



end.
