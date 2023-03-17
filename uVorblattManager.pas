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
    class procedure StaticShowVorblatt(aOkButtonVisible: Boolean; aAnalyseID, aAnalyseVorblattID: Integer; aAfterOkClick: TAfterOkClick = nil); static;
    function IU_AnalyseVorblatt(aAnalyseID, aVorblattID: Integer; aID: Integer = 0): Integer;
    class function StaticIU_AnalyseVorblatt(aAnalyseID, aVorblattID: Integer; aID: Integer = 0): Integer; static;
    procedure D_AnalyseVorblattAnalyseID(aAnalyseID: Integer);
    procedure D_AnalyseVorblattID(aID: Integer);
    procedure D_AnalyseVorblattVorblattID(aVorblattID: Integer);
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

procedure TVorblattManager.D_AnalyseVorblattAnalyseID(aAnalyseID: Integer);
begin
  fAnalyseVorblattDB.D_AnalyseVorblatt(0, // aID
                                       aAnalyseID,
                                       0 // aVorblattID
                                       );
end;

procedure TVorblattManager.D_AnalyseVorblattID(aID: Integer);
begin
  fAnalyseVorblattDB.D_AnalyseVorblatt(aID, // aID
                                       0, // aAnalyseID
                                       0 // aVorblattID
                                       );
end;

procedure TVorblattManager.D_AnalyseVorblattVorblattID(aVorblattID: Integer);
begin
  fAnalyseVorblattDB.D_AnalyseVorblatt(0, // aID
                                       0, // aAnalyseID
                                       aVorblattID
                                       );
end;

function TVorblattManager.IU_AnalyseVorblatt(aAnalyseID, aVorblattID: Integer; aID: Integer = 0): Integer;
begin
  result := fAnalyseVorblattDB.IU_AnalyseVorblatt(aAnalyseID, aVorblattID, aID);
end;

class function TVorblattManager.StaticIU_AnalyseVorblatt(aAnalyseID, aVorblattID: Integer; aID: Integer = 0): Integer;
var
  mVorblattManager: TVorblattManager;
begin
  mVorblattManager:= TVorblattManager.Create;
  try
    if(aID > 0)
    then mVorblattManager.D_AnalyseVorblattID(aID)
    else if(aAnalyseID > 0)
    then mVorblattManager.D_AnalyseVorblattAnalyseID(aAnalyseID);

    result := mVorblattManager.IU_AnalyseVorblatt(aAnalyseID, aVorblattID, aID);
  finally
    mVorblattManager.Free;
  end;
end;

class procedure TVorblattManager.StaticShowVorblatt(aOkButtonVisible: Boolean; aAnalyseID, aAnalyseVorblattID: Integer; aAfterOkClick: TAfterOkClick = nil);
var
  I: Integer;
  mVorblattForm: TVorblattForm;
  // ------------------
  procedure Init(aVorblattForm: TVorblattForm);
  begin
    aVorblattForm.AnalyseID := aAnalyseID;
    aVorblattForm.AnalyseVorblattID := aAnalyseVorblattID;
    aVorblattForm.AfterOkClick := nil;
    aVorblattForm.AfterOkClick := aAfterOkClick;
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
      Init(TVorblattForm(Screen.Forms[i]));
      exit;
    end;//if
  end;

  mVorblattForm := TVorblattForm.Create(nil);
  Init(mVorblattForm);
  mVorblattForm.Show;
end;



end.
