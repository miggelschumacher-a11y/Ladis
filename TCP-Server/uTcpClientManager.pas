unit uTcpClientManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uLkJson,  uTcpManager, uTcpMessage;

type
  TTcpClientMessage = class(TTcpMessage, ITcpMessage)
  end;

  ITcpClientManager = interface(ITcpManager)
  end;

  TTcpClientManager = class(TTcpManager, ITcpClientManager)
  private
    fMitarbeiterNachname: string;
    fMitarbeiterNr: Integer;
    fMitarbeiterVorname: string;
  protected
    function GetDefaultPort: Integer; override;
  public
    procedure Anmelden(aMitarbeitNr: Integer; const aVorname, aNachname: string);
    procedure MessageHeader(aJSON: TlkJSONobject);
    property MitarbeiterNachname: string read fMitarbeiterNachname write fMitarbeiterNachname;
    property MitarbeiterNr: Integer read fMitarbeiterNr write fMitarbeiterNr;
    property MitarbeiterVorname: string read fMitarbeiterVorname write fMitarbeiterVorname;
  end;

  var
    gTcpClientManager: TTcpClientManager;

implementation



{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TTcpClientManager ***********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TTcpClientManager.Anmelden(aMitarbeitNr: Integer; const aVorname, aNachname: string);
var
  mJSON: TlkJSONobject;
begin
  MitarbeiterNr := aMitarbeitNr;
  MitarbeiterVorname := aVorname;
  MitarbeiterNachname := aNachname;
  mJSON := TlkJSONobject.Create();
  try
    MessageHeader(mJSON);
    mJSON.Add('MessageKategorie',Integer(TMessageKategorie.mkgAnmelden));
  finally
    mJSON.Free;
  end;
end;

function TTcpClientManager.GetDefaultPort: Integer;
begin
  result := 50012;
end;

procedure TTcpClientManager.MessageHeader(aJSON: TlkJSONobject);
begin
  aJSON.Add('ClientIP',GetIP);
  aJSON.Add('MitarbeitNr',MitarbeiterNr);
  aJSON.Add('Vorname',MitarbeiterVorname);
  aJSON.Add('Nachname',MitarbeiterNachname);
end;



end.
