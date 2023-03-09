unit uCheckParameter;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uPruefPara,
  uStringlistEx;

type
  {{
  Einige Kunden haben spezifische Parameter.
  Das heißt, unsere Parameter werden in einer Tabelle denen des Kunden zugeordnet.
  Dieses ist die abstrakte Basis-Klasse, die prüft, ob es für die Ladis-Parameter
  einen entsprechende Wert vom Kunden gibt.
  }
  TCheckParameter = class abstract(TInterfacedObject)
  protected
    fListe: TStringlistEx;
    fPruefPara: TPruefPara;
    procedure EvalParaNichtGefunden(var aMsg: TMessage);
    procedure PrepEmail(var aEmailPara: TStringList; aInfo: TStringList; aKundeNr: Integer); virtual;
  public
    constructor Create(const aConnectionString: string); reintroduce;
    destructor Destroy; override;
    procedure EmailAnSachbearbeiter(aInfo: TStringList; aKundeNr: Integer);
    {{
    Thread zum Prüfen der Parameter aufrufen.
    "aParameterListe" ist normalerweise identisch mit "fListe" dieser Klasse.
    }
    procedure Pruefen(aParameterListe: TStringList); virtual;
    property Liste: TStringlistEx read fListe;
  end;


implementation

uses
  uEmail, JclAnsiStrings, Calls, Typen ;

{
************************************************************************************************************************************************************************************************************************************************* TCheckParameter **************************************************************************************************************************************************************************************************************************************************
}
constructor TCheckParameter.Create(const aConnectionString: string);
begin
  inherited Create;
  fListe := TStringlistEx.Create;
  fPruefPara := TPruefPara.Create(aConnectionString, Application.MainFormHandle);
end;

destructor TCheckParameter.Destroy;
//var
//  I, j: Integer;
begin
//  for I := 0 to Liste.Count-1 do
//  begin
//    if Assigned(Liste.Objects[i]) then
//    begin
//      if (Liste.Objects[i] is TStringlist) then
//      begin
//        for j := 0 to (Liste.Objects[i] as TStringlist).Count-1 do
//        begin
//          (Liste.Objects[i] as TStringlist).Objects[j].Free;
//        end;
//        (Liste.Objects[i] as TStringlist).Free;
//      end;
//      Liste.Objects[i].Free;
//    end;
//  end;

  fListe.Free;
  inherited Destroy;
end;

procedure TCheckParameter.EmailAnSachbearbeiter(aInfo: TStringList; aKundeNr: Integer);
var
  mEmailPara : TStringlist;
begin
  mEmailPara := TStringlist.Create;
  try
    PrepEmail(mEmailPara, aInfo, aKundeNr);
    TEmail.StaticSendeEmailSMTP(mEmailPara);
  finally
    mEmailPara.Free;
  end;
end;

procedure TCheckParameter.EvalParaNichtGefunden(var aMsg: TMessage);
var
  mInfo: TStringlist;
begin
  case aMsg.Msg of
    cOnParaNichtGefunden:
    begin
      mInfo := TStringList.Create;
      try
        mInfo.AddStrings(TStringList(Pointer(aMsg.WParam)));
        if inSendMessage then
          ReplyMessage(1);

        try
          // aMsg.LParam -> KundeNr
          EmailAnSachbearbeiter(mInfo, aMsg.LParam );
        except
          on E : EKeineEmailAdresseVorhanden do
            LadisMessage(E.Message);
        end;
      finally
        mInfo.Free;
      end;
    end;
  end;//case
end;

procedure TCheckParameter.PrepEmail(var aEmailPara: TStringList; aInfo: TStringList; aKundeNr: Integer);
var
  mEmailAdressen : TStringlist;
  i : integer;
begin
  mEmailAdressen := TStringlist.Create;
  try
    aEmailPara.Values[TEmail.cParaEmailTyp] := TEmail.cEmailTyp[TEmail.TEmailTyp.ParaCheckFehler];
    TEmail.LadeEmailAdressen(aEmailPara,mEmailAdressen);

    if (mEmailAdressen.Count <= 0) then
      raise EKeineEmailAdresseVorhanden.Create(
                                        'Dieser Kunde hat spezifische Parameter!'
                             + #13#10 + 'Für den oder die untenstehenden ist nichts hinterlegt!'
                             + #13#10 + 'Bitte melden Sie dieses Ihren Vorgesetzten und prüfen Sie die relevanten Parameter!'
                             + #13#10 + #13#10 + aInfo.Text);

    aEmailPara.Values['From'] := 'Ladis@intertek.com';
    for I := 0 to mEmailAdressen.Count-1 do
      aEmailPara.Values['to'+ StrPadLeft(IntToStr(i+1),2,'0')] := mEmailAdressen[i];

    aEmailPara.Values['Subject'] := Format('Fehler bei Parameter-Check für Kunde "%d"',[aKundeNr]);
    aEmailPara.Values['fuss'] := 'true';
    for I := 0 to aInfo.Count-1 do
    begin
      aEmailPara.Values['Body'] := aEmailPara.Values['Body'] + aInfo[i] + '<br>';
    end;

    aEmailPara.Values['Body'] := aEmailPara.Values['Body'] + '<br><br>';
  finally
    mEmailAdressen.Free;
  end;
end;

{{
Thread zum Prüfen der Parameter aufrufen.
"aParameterListe" ist normalerweise identisch mit "fListe" dieser Klasse.
}
procedure TCheckParameter.Pruefen(aParameterListe: TStringList);
begin
  fPruefPara.AddParameter(aParameterListe);
end;





end.
