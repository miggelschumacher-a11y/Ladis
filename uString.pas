unit uString;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs;

type
  //1 String als Objekt
  TString = class(TInterfacedObject)
  private
    fText: string;
  public
    constructor Create(const aText: string);
    //1 Umlaute durch HTML-Codes ersetzen
    class function StaticUmlautHTML(const aText: string): string; static;
    class function StaticGetText(var aQuelle; aLaenge: integer): string;
    class procedure StaticSendString(aTargetHandle: HWND; aMessageNr: integer; const aText: string; aLParam: LPARAM); static;
    property Text: string read fText write fText;
  end;


implementation

uses
  Sonstig,JclStrings, Typen;

{
***************************************************************************************************************************************************************************************************************************************************** TString ******************************************************************************************************************************************************************************************************************************************************
}
constructor TString.Create(const aText: string);
begin
  inherited Create;
  fText := aText;
end;

class function TString.StaticGetText(var aQuelle; aLaenge: integer): string;
var
  s: astring;
begin
  Sonstig.GetStr(s, aQuelle, aLaenge);
  result := s;
end;


//1 Umlaute durch HTML-Codes ersetzen
class function TString.StaticUmlautHTML(const aText: string): string;
begin
  result := aText;
  StrReplace(result,'ä','&auml;',[rfReplaceAll]);
  StrReplace(result,'Ä','&Auml;',[rfReplaceAll]);
  StrReplace(result,'ö','&ouml;',[rfReplaceAll]);
  StrReplace(result,'Ö','&Ouml;',[rfReplaceAll]);
  StrReplace(result,'ü','&uuml;',[rfReplaceAll]);
  StrReplace(result,'Ü','&Uuml;',[rfReplaceAll]);
  StrReplace(result,'ß','&szml;',[rfReplaceAll]);
end;

class procedure TString.StaticSendString(aTargetHandle: HWND; aMessageNr: integer; const aText: string; aLParam: LPARAM);
var
  S: PChar;
begin
  if aTargetHandle <= 0 then
    exit;

  // Free at target!
  S := StrNew(PChar(AText));
  try
    PostMessage(aTargetHandle, aMessageNr, WPARAM(S), aLParam);
  except
    StrDispose(S);
    raise;
  end;
end;



end.
