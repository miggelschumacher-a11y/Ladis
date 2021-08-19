unit uModulPreis;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uPreis;

type
  IModulPreis = interface(IInterface)
    procedure SetPreis(aPreis: IPreis); stdcall;
    function GetLadisSatzNr: Integer; stdcall;
    function GetPreisKat2: IPreis; stdcall;
    function GetPreisKat4: IPreis; stdcall;
    function GetSonderPreis: IPreis; stdcall;
    function GetVkPreis: IPreis; stdcall;
    property VkPreis: IPreis read GetVkPreis;
    property PreisKat2: IPreis read GetPreisKat2;
    property PreisKat4: IPreis read GetPreisKat4;
    property SonderPreis: IPreis read GetSonderPreis;
    property LadisSatzNr: Integer read GetLadisSatzNr;
  end;

  TErzeugeModulPreis = function (aNummer: Integer; const aBezeichnung: string; aLadisSatzNr: Integer): IModulPreis of object;
  TModulPreis = class(TInterfacedObject, IModulPreis)
  private
    fPreisKat2: IPreis;
    fSonderPreis: IPreis;
    fVkPreis: IPreis;
    fPreisKat4: IPreis;
  protected
    fLadisSatzNr: Integer;
  public
    function GetLadisSatzNr: Integer; stdcall;
    function GetPreisKat2: IPreis; stdcall;
    function GetSonderPreis: IPreis; stdcall;
    function GetVkPreis: IPreis; stdcall;
    procedure SetPreis(aPreis: IPreis); stdcall;
    function ErzeugeModulPreis(aNummer: Integer; const aBezeichnung: string; aLadisSatzNr: Integer): IModulPreis; virtual; abstract;
    function GetPreisKat4: IPreis; stdcall;
    property LadisSatzNr: Integer read GetLadisSatzNr;
    property PreisKat2: IPreis read GetPreisKat2;
    property SonderPreis: IPreis read GetSonderPreis;
    property VkPreis: IPreis read GetVkPreis;
    property PreisKat4: IPreis read GetPreisKat4;
  end;


implementation

{
*************************************************************************************************************************************************************************************************************************************************** TModulPreis ****************************************************************************************************************************************************************************************************************************************************
}
function TModulPreis.GetLadisSatzNr: Integer;
begin
  result := fLadisSatzNr;
end;

function TModulPreis.GetPreisKat2: IPreis;
begin
  result := fPreisKat2;
end;

function TModulPreis.GetPreisKat4: IPreis;
begin
  result := fPreisKat4;
end;

function TModulPreis.GetSonderPreis: IPreis;
begin
  result := fSonderPreis;
end;

function TModulPreis.GetVkPreis: IPreis;
begin
  result := fVkPreis;
end;

procedure TModulPreis.SetPreis(aPreis: IPreis);
begin
  case aPreis.Kategorie02 of
    pkago02VkPreis: fVkPreis := aPreis.Copy;
    pkago02PreisKat2: fPreisKat2 := aPreis.Copy;
    pkago02PreisKat4: fPreisKat4 := aPreis.Copy;
    pkago02SonderPreis: fSonderPreis := aPreis.Copy;
  end; //case
end;



end.

