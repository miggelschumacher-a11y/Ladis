unit uMailManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uEMail;

type
  TMailManager = class(TInterfacedObject)
  private
    fEmail: TEmail;
  public
    constructor Create;
    destructor Destroy; override;
    procedure LadeVersandBCC(aAfterLoadEmailAdress: TAfterLoadEmailAdress = nil);
    class procedure StaticShowVersandMailBCC; static;
    procedure LoescheAdresse(aID: Integer);
    function IU_VersandBCC(const aEmailTyp, aEmailAdresse: string; aAktiv, aKundeNr: Integer; aAngelegtAm: TDatetime; const aAngelegtVon: string; aID: Integer = 0): Integer;
    property Email: TEmail read fEmail write fEmail;
  end;


implementation


uses Calls, uEmailEx;
{
*************************************************************************************************************************************************************************************************************************************************** TMailManager ***************************************************************************************************************************************************************************************************************************************************
}
constructor TMailManager.Create;
begin
  inherited Create;
  fEmail := TEmail.Create(nil);
end;

destructor TMailManager.Destroy;
begin
  FreeAndNil(fEmail);
  inherited Destroy;
end;

function TMailManager.IU_VersandBCC(const aEmailTyp, aEmailAdresse: string; aAktiv, aKundeNr: Integer; aAngelegtAm: TDatetime; const aAngelegtVon: string; aID: Integer = 0): Integer;
var
  mAngelegtAm: TDatetime;
  mAngelegtVon: string;
begin
  if(aID = 0)
  then begin
    mAngelegtAm:= now;
    mAngelegtVon:= Calls.ZugriffKomplettName;
  end else
  begin
    mAngelegtAm:= aAngelegtAm;
    mAngelegtVon:= aAngelegtVon;
  end;//if

  result := fEmail.IU_VersandBCC(Trim(aEmailTyp),
                                 Trim(aEmailAdresse),
                                 aAktiv,
                                 aKundeNr,
                                 mAngelegtAm,
                                 mAngelegtVon,
                                 aID);
end;

procedure TMailManager.LadeVersandBCC(aAfterLoadEmailAdress: TAfterLoadEmailAdress = nil);
var
  mPara : TStringlist;
begin
  mPara := TStringlist.Create;
  try
    mPara.Values[TEmail.cOrderBy] := 'ID';
    mPara.Values[TEmail.cParaAktiv] := IntToStr(Integer(TEmail.TEmailStatus.Alle));
    mPara.Values[TEmail.cParaEmailTyp] := TEmail.cEmailTyp[TEmail.TEmailTyp.VersandBCC];
    fEmail.LadeEmailAdressen(mPara);

    if Assigned(aAfterLoadEmailAdress)
    then aAfterLoadEmailAdress(fEmail.qrEmail);
  finally
    mPara.Free;
  end;
end;

procedure TMailManager.LoescheAdresse(aID: Integer);
begin
  fEmail.LoescheAdresse(aID);
end;

class procedure TMailManager.StaticShowVersandMailBCC;
var
  mEmailExForm: TEmailExForm;
  i : integer;
begin
  for I := 0 to Screen.FormCount-1 do
  begin
    if (Screen.Forms[i] is TEmailExForm) then
    begin
      Screen.Forms[i].BringToFront;
      Screen.Forms[i].WindowState := TWindowState.wsNormal;
      exit;
    end;
  end;

  Application.CreateForm(TEmailExForm,mEmailExForm);
  mEmailExForm.Show
end;



end.
