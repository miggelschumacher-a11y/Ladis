unit uProtokollSharedTypes;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs;

type
  TProtokollEintrag = (preKeinDatum, preStartDatum, preEndDatum, preKomplett);
  {{
  Dieses Interface wurde nachträglich am 08.01.2024 eingebaut.
  Seine Deklaration befindet sich in der Unit "uInterfaces".
  Der Grund für den Einbau war, dass das Package „LaborManager.bpl“ sonst die Unit “uProtokoll“
  laden müsste, die aber weitere Units verwendet, die dann ebenfalls in das Package eingebunden werden
  wodurch dieses unnötig groß werden würde.
  }
  IProtokoll = interface(IInterface)
    procedure CheckProtokollOrdner;
    procedure SaveProtokoll;
    procedure AddFehlerEintraege(aEintraege: TStrings; aEintragFormat: TProtokollEintrag = preKeinDatum);
    procedure AddFehlerEintrag(const aText: string; aEintragFormat: TProtokollEintrag = preKeinDatum);
    procedure AddProtokollEintraege(aEintraege: TStrings; aEintragFormat: TProtokollEintrag = preKeinDatum);
    procedure AddProtokollEintrag(const aText: string; aEintragFormat: TProtokollEintrag = preKeinDatum);
    procedure SendeFehler;
    procedure AddFooterFehlerListe(aAuchWennLeer: Boolean = true);
    procedure AddFooterProtokoll(aAuchWennLeer: Boolean = true);
    procedure AddHeaderFehlerListe(aAuchWennLeer: Boolean = true);
    procedure AddHeaderProtokoll(aAuchWennLeer: Boolean = true);
    procedure InsertHeader(aListe: TStringList; aIndex: Integer; aAuchWennLeer: Boolean = false);
    procedure ProtokollEnde;
    procedure ProtokollStart;
    function GetFehlerListe: TStringList; stdcall;
    property FehlerListe: TStringList read GetFehlerListe;
  end;


implementation


end.
