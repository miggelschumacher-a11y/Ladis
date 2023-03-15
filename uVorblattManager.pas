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
    class procedure StaticShowVorblatt(aAnalyseID: Integer); static;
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

class procedure TVorblattManager.StaticShowVorblatt(aAnalyseID: Integer);
var
  I: Integer;
  mVorblattForm: TVorblattForm;
begin
  for I := 0 to Screen.FormCount - 1
  do begin
    if (Screen.Forms[i] is TVorblattForm)
    then begin
      Screen.Forms[i].WindowState := TWindowState.wsNormal;
      Screen.Forms[i].BringToFront;
      TVorblattForm(Screen.Forms[i]).AnalyseID := aAnalyseID;
      exit;
    end;//if
  end;

  mVorblattForm := TVorblattForm.Create(nil);
  mVorblattForm.AnalyseID := aAnalyseID;
  mVorblattForm.Show;
end;



end.
